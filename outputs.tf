output "api_gateway_url" {
  description = "API Gateway invoke URL"
  value       = aws_apigatewayv2_stage.default.invoke_url
}

output "api_gateway_id" {
  description = "API Gateway ID"
  value       = aws_apigatewayv2_api.api_gateway.id
}

output "recipe_service_lambda_name" {
  description = "Recipe Service Lambda function name"
  value       = var.recipe_service_state_key != "" ? data.terraform_remote_state.recipe_service[0].outputs.lambda_function_name : null
}

output "recipe_service_lambda_invoke_arn" {
  description = "Recipe Service Lambda function invoke ARN"
  value       = var.recipe_service_state_key != "" ? data.terraform_remote_state.recipe_service[0].outputs.lambda_function_invoke_arn : null
}

output "recipe_generation_service_lambda_name" {
  description = "Recipe Generation Service Lambda function name"
  value       = var.recipe_generation_service_state_key != "" ? data.terraform_remote_state.recipe_generation_service[0].outputs.lambda_function_name : null
}

output "recipe_generation_service_lambda_invoke_arn" {
  description = "Recipe Generation Service Lambda function invoke ARN"
  value       = var.recipe_generation_service_state_key != "" ? data.terraform_remote_state.recipe_generation_service[0].outputs.lambda_function_invoke_arn : null
}

