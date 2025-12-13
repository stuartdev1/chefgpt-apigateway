terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket = "chefgpt-terraform-state-766542705798"
    key    = "apigateway/terraform.tfstate"
    region = "us-east-1"
  }
}

provider "aws" {
  region = var.aws_region
}

# Remote State - Recipe Service Lambda (optional)
data "terraform_remote_state" "recipe_service" {
  count   = var.recipe_service_state_key != "" ? 1 : 0
  backend = "s3"

  config = {
    bucket = "chefgpt-terraform-state-766542705798"
    key    = var.recipe_service_state_key
    region = "us-east-1"
  }
}

# Remote State - Recipe Generation Service Lambda (optional)
data "terraform_remote_state" "recipe_generation_service" {
  count   = var.recipe_generation_service_state_key != "" ? 1 : 0
  backend = "s3"

  config = {
    bucket = "chefgpt-terraform-state-766542705798"
    key    = var.recipe_generation_service_state_key
    region = "us-east-1"
  }
}

# Remote State - User Service (optional, for Cognito User Pool)
data "terraform_remote_state" "user_service" {
  count   = var.user_service_state_key != "" ? 1 : 0
  backend = "s3"

  config = {
    bucket = "chefgpt-terraform-state-766542705798"
    key    = var.user_service_state_key
    region = "us-east-1"
  }
}

# HTTP API Gateway
resource "aws_apigatewayv2_api" "api_gateway" {
  name          = "${var.project_name}-api"
  protocol_type = "HTTP"
  description   = "API Gateway for ${var.project_name} service Lambdas"

  cors_configuration {
    allow_origins = ["*"]
    allow_methods = ["*"]
    allow_headers = ["*"]
    max_age       = 300
  }

  tags = {
    Name        = "${var.project_name}-api"
    Project     = var.project_name
    Environment = "dev"
  }
}

# API Gateway Integration with Recipe Service Lambda
resource "aws_apigatewayv2_integration" "recipe_service" {
  count = var.recipe_service_state_key != "" ? 1 : 0

  api_id           = aws_apigatewayv2_api.api_gateway.id
  integration_type = "AWS_PROXY"

  integration_uri    = data.terraform_remote_state.recipe_service[0].outputs.lambda_function_invoke_arn
  integration_method = "POST"
}

# Lambda Permissions for API Gateway to invoke Lambdas
resource "aws_lambda_permission" "recipe_service_api_gateway" {
  count = var.recipe_service_state_key != "" ? 1 : 0

  statement_id  = "AllowExecutionFromAPIGateway-RecipeService"
  action        = "lambda:InvokeFunction"
  function_name = data.terraform_remote_state.recipe_service[0].outputs.lambda_function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.api_gateway.execution_arn}/*/*"
}

# API Gateway Integration with Recipe Generation Service Lambda
resource "aws_apigatewayv2_integration" "recipe_generation_service" {
  count = var.recipe_generation_service_state_key != "" ? 1 : 0

  api_id           = aws_apigatewayv2_api.api_gateway.id
  integration_type = "AWS_PROXY"

  integration_uri    = data.terraform_remote_state.recipe_generation_service[0].outputs.lambda_function_invoke_arn
  integration_method = "POST"
}

# Lambda Permission for API Gateway to invoke Recipe Generation Service
resource "aws_lambda_permission" "recipe_generation_service_api_gateway" {
  count = var.recipe_generation_service_state_key != "" ? 1 : 0

  statement_id  = "AllowExecutionFromAPIGateway-RecipeGeneration"
  action        = "lambda:InvokeFunction"
  function_name = data.terraform_remote_state.recipe_generation_service[0].outputs.lambda_function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.api_gateway.execution_arn}/*/*"
}

# Get Cognito User Pool ID and Client ID from remote state or variable
locals {
  cognito_user_pool_id        = var.cognito_user_pool_id != "" ? var.cognito_user_pool_id : (var.user_service_state_key != "" ? data.terraform_remote_state.user_service[0].outputs.cognito_user_pool_id : "")
  cognito_user_pool_client_id = var.user_service_state_key != "" ? data.terraform_remote_state.user_service[0].outputs.cognito_user_pool_client_id : ""
  # Extract region from user pool ID (format: us-east-1_XXXXXXXXX) or use var.aws_region
  cognito_region = local.cognito_user_pool_id != "" && length(split("_", local.cognito_user_pool_id)) > 0 ? split("_", local.cognito_user_pool_id)[0] : var.aws_region
  
  # Authorization configuration for routes
  # Use JWT authorization when Cognito user pool is available, otherwise NONE
  route_authorization_type = local.cognito_user_pool_id != "" ? "JWT" : "NONE"
  # Safely reference authorizer ID - use try() to handle case when authorizer doesn't exist (count = 0)
  route_authorizer_id = local.cognito_user_pool_id != "" ? try(aws_apigatewayv2_authorizer.cognito_authorizer[0].id, null) : null
}

# Cognito Authorizer for API Gateway
resource "aws_apigatewayv2_authorizer" "cognito_authorizer" {
  count = local.cognito_user_pool_id != "" ? 1 : 0

  api_id           = aws_apigatewayv2_api.api_gateway.id
  authorizer_type  = "JWT"
  identity_sources = ["$request.header.Authorization"]
  name             = "${var.project_name}-cognito-authorizer"

  jwt_configuration {
    # Include client ID in audience if available (best practice for Cognito)
    audience = local.cognito_user_pool_client_id != "" ? [local.cognito_user_pool_client_id] : []
    issuer   = "https://cognito-idp.${local.cognito_region}.amazonaws.com/${local.cognito_user_pool_id}"
  }
}

# Routes are now defined in routes.tf based on openapi.yaml
# See routes.tf for route definitions

# API Gateway Stage
resource "aws_apigatewayv2_stage" "default" {
  api_id = aws_apigatewayv2_api.api_gateway.id
  name   = var.api_gateway_stage_name
  # Only auto-deploy if at least one service has routes configured
  auto_deploy = var.recipe_service_state_key != "" || var.recipe_generation_service_state_key != ""

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.api_gateway_logs.arn
    format = jsonencode({
      requestId      = "$context.requestId"
      ip             = "$context.identity.sourceIp"
      requestTime    = "$context.requestTime"
      httpMethod     = "$context.httpMethod"
      routeKey       = "$context.routeKey"
      status         = "$context.status"
      protocol       = "$context.protocol"
      responseLength = "$context.responseLength"
    })
  }

  # Ensure log group exists before stage is created
  depends_on = [
    aws_cloudwatch_log_group.api_gateway_logs
  ]

  tags = {
    Name        = "${var.project_name}-api-stage"
    Project     = var.project_name
    Environment = "dev"
  }
}

# CloudWatch Log Group for API Gateway
resource "aws_cloudwatch_log_group" "api_gateway_logs" {
  name              = "/aws/apigateway/${aws_apigatewayv2_api.api_gateway.name}"
  retention_in_days = 14

  tags = {
    Name        = "${var.project_name}-api-gateway-logs"
    Project     = var.project_name
    Environment = "dev"
  }
}

