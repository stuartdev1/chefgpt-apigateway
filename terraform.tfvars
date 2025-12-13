# AWS Configuration (matches chefgpt-aws-config)
aws_region  = "us-east-1"
project_name = "chefGPT"

# Lambda Configuration
lambda_function_name = "chefgpt-bff"
lambda_runtime       = "python3.11"
lambda_handler       = "lambda_function.lambda_handler"
lambda_timeout       = 30
lambda_memory_size   = 256

# API Gateway Configuration
api_gateway_stage_name = "$default"

# Recipe Service Configuration
# Option 1: Use remote state (when recipe service repo is deployed)
# recipe_service_state_key = "recipe-service/terraform.tfstate"

# Recipe Generation Service Configuration
# Option 1: Use remote state (when recipe generation service repo is deployed)
recipe_generation_service_state_key = "chefgpt-recipe-generation-service/terraform.tfstate"

# Option 2: Provide Lambda details directly (if remote state not available)
# recipe_generation_service_lambda_invoke_arn = "arn:aws:lambda:us-east-1:766542705798:function:chefgpt-recipe-generation-service"
# recipe_generation_service_lambda_name = "chefgpt-recipe-generation-service"

# Option 2: Provide Lambda details directly (if remote state not available)
# recipe_service_lambda_invoke_arn = "arn:aws:lambda:us-east-1:766542705798:function:chefgpt-recipe-service"
# recipe_service_lambda_name = "chefgpt-recipe-service"

