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
  value       = local.recipe_service_lambda_name != "" ? local.recipe_service_lambda_name : null
}

output "recipe_service_lambda_invoke_arn" {
  description = "Recipe Service Lambda function invoke ARN"
  value       = local.recipe_service_lambda_invoke_arn != "" ? local.recipe_service_lambda_invoke_arn : null
}

