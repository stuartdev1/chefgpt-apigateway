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

# Locals to get recipe service Lambda details from remote state or variables
locals {
  recipe_service_lambda_invoke_arn = var.recipe_service_state_key != "" ? data.terraform_remote_state.recipe_service[0].outputs.lambda_function_invoke_arn : var.recipe_service_lambda_invoke_arn
  recipe_service_lambda_name       = var.recipe_service_state_key != "" ? data.terraform_remote_state.recipe_service[0].outputs.lambda_function_name : var.recipe_service_lambda_name
  recipe_generation_lambda_invoke_arn = var.recipe_generation_service_state_key != "" ? data.terraform_remote_state.recipe_generation_service[0].outputs.lambda_function_invoke_arn : var.recipe_generation_service_lambda_invoke_arn
  recipe_generation_lambda_name       = var.recipe_generation_service_state_key != "" ? data.terraform_remote_state.recipe_generation_service[0].outputs.lambda_function_name : var.recipe_generation_service_lambda_name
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
  count = local.recipe_service_lambda_invoke_arn != "" ? 1 : 0

  api_id           = aws_apigatewayv2_api.api_gateway.id
  integration_type = "AWS_PROXY"

  integration_uri    = local.recipe_service_lambda_invoke_arn
  integration_method = "POST"
}

# Lambda Permission for API Gateway to invoke Recipe Service
resource "aws_lambda_permission" "recipe_service_api_gateway" {
  count = local.recipe_service_lambda_name != "" ? 1 : 0

  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = local.recipe_service_lambda_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.api_gateway.execution_arn}/*/*"
}

# Recipes Route - POST /api/recipes
resource "aws_apigatewayv2_route" "recipes_post" {
  count = local.recipe_service_lambda_invoke_arn != "" ? 1 : 0

  api_id    = aws_apigatewayv2_api.api_gateway.id
  route_key = "POST /api/recipes"
  target    = "integrations/${aws_apigatewayv2_integration.recipe_service[0].id}"
}

# API Gateway Integration with Recipe Generation Service Lambda
resource "aws_apigatewayv2_integration" "recipe_generation_service" {
  count = local.recipe_generation_lambda_invoke_arn != "" ? 1 : 0

  api_id           = aws_apigatewayv2_api.api_gateway.id
  integration_type = "AWS_PROXY"

  integration_uri    = local.recipe_generation_lambda_invoke_arn
  integration_method = "POST"
}

# Lambda Permission for API Gateway to invoke Recipe Generation Service
resource "aws_lambda_permission" "recipe_generation_service_api_gateway" {
  count = local.recipe_generation_lambda_name != "" ? 1 : 0

  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = local.recipe_generation_lambda_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.api_gateway.execution_arn}/*/*"
}

# Recipe Generation Route - POST /api/generate-recipes
resource "aws_apigatewayv2_route" "generate_recipes_post" {
  count = local.recipe_generation_lambda_invoke_arn != "" ? 1 : 0

  api_id    = aws_apigatewayv2_api.api_gateway.id
  route_key = "POST /api/generate-recipes"
  target    = "integrations/${aws_apigatewayv2_integration.recipe_generation_service[0].id}"
}

# Default Route - Removed for now
# Unmatched routes will return 404 automatically
# Can add back later with a default handler Lambda if needed

# API Gateway Stage
resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.api_gateway.id
  name        = var.api_gateway_stage_name
  auto_deploy = true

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

