variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "chefGPT"
}

variable "lambda_function_name" {
  description = "Name of the Lambda function"
  type        = string
  default     = "chefgpt-bff"
}

variable "lambda_runtime" {
  description = "Lambda runtime (e.g., python3.11, nodejs20.x)"
  type        = string
  default     = "python3.11"
}

variable "lambda_handler" {
  description = "Lambda handler function"
  type        = string
  default     = "lambda_function.lambda_handler"
}

variable "lambda_timeout" {
  description = "Lambda function timeout in seconds"
  type        = number
  default     = 30
}

variable "lambda_memory_size" {
  description = "Lambda function memory size in MB"
  type        = number
  default     = 256
}

variable "api_gateway_stage_name" {
  description = "API Gateway stage name"
  type        = string
  default     = "$default"
}

variable "recipe_service_state_key" {
  description = "Terraform state key for recipe service (e.g., recipe-service/terraform.tfstate). Leave empty to skip creating recipe service resources."
  type        = string
  default     = ""
}

variable "recipe_generation_service_state_key" {
  description = "Terraform state key for recipe generation service (e.g., chefgpt-recipe-generation-service/terraform.tfstate). Leave empty to skip creating recipe generation service resources."
  type        = string
  default     = ""
}

variable "user_service_state_key" {
  description = "Terraform state key for user service (e.g., user-service/terraform.tfstate). Used to get Cognito user pool ID for authorizer. Leave empty if using cognito_user_pool_id directly."
  type        = string
  default     = ""
}

variable "cognito_user_pool_id" {
  description = "Cognito User Pool ID for API Gateway authorizer. If not provided and user_service_state_key is set, will be retrieved from remote state."
  type        = string
  default     = ""
}

