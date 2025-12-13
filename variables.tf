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
  description = "Terraform state key for recipe service (e.g., recipe-service/terraform.tfstate). Leave empty to use direct Lambda ARN variables instead."
  type        = string
  default     = ""
}

variable "recipe_service_lambda_invoke_arn" {
  description = "Recipe Service Lambda invoke ARN (required if recipe_service_state_key is empty)"
  type        = string
  default     = ""
}

variable "recipe_service_lambda_name" {
  description = "Recipe Service Lambda function name (required if recipe_service_state_key is empty)"
  type        = string
  default     = ""
}

variable "recipe_generation_service_state_key" {
  description = "Terraform state key for recipe generation service (e.g., chefgpt-recipe-generation-service/terraform.tfstate). Leave empty to use direct Lambda ARN variables instead."
  type        = string
  default     = ""
}

variable "recipe_generation_service_lambda_invoke_arn" {
  description = "Recipe Generation Service Lambda invoke ARN (required if recipe_generation_service_state_key is empty)"
  type        = string
  default     = ""
}

variable "recipe_generation_service_lambda_name" {
  description = "Recipe Generation Service Lambda function name (required if recipe_generation_service_state_key is empty)"
  type        = string
  default     = ""
}

