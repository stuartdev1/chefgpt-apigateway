# AWS Configuration (matches chefgpt-aws-config)
aws_region   = "us-east-1"
project_name = "chefGPT"

# API Gateway Configuration
api_gateway_stage_name = "$default"

# Service State Keys
# These reference the Terraform state files from the service repositories
recipe_service_state_key            = "recipe-service/terraform.tfstate"
recipe_generation_service_state_key = "chefgpt-recipe-generation-service/terraform.tfstate"
# user_service_state_key = "user-service/terraform.tfstate"  # Uncomment if user service has remote state configured
# cognito_user_pool_id = "us-east-1_XXXXXXXXX"  # Or provide Cognito User Pool ID directly

