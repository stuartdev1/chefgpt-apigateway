# Routes generated from OpenAPI spec (openapi.yaml)
# This file maintains routes in sync with the OpenAPI specification

# Recipe Service Routes
resource "aws_apigatewayv2_route" "recipes_post" {
  count = var.recipe_service_state_key != "" ? 1 : 0

  api_id             = aws_apigatewayv2_api.api_gateway.id
  route_key          = "POST /api/recipes"
  target             = "integrations/${aws_apigatewayv2_integration.recipe_service[0].id}"
  authorization_type = local.route_authorization_type
  authorizer_id      = local.route_authorizer_id

  depends_on = [
    aws_apigatewayv2_integration.recipe_service,
    aws_apigatewayv2_authorizer.cognito_authorizer
  ]
}

resource "aws_apigatewayv2_route" "recipes_get" {
  count = var.recipe_service_state_key != "" ? 1 : 0

  api_id             = aws_apigatewayv2_api.api_gateway.id
  route_key          = "GET /api/recipes"
  target             = "integrations/${aws_apigatewayv2_integration.recipe_service[0].id}"
  authorization_type = local.route_authorization_type
  authorizer_id      = local.route_authorizer_id

  depends_on = [
    aws_apigatewayv2_integration.recipe_service,
    aws_apigatewayv2_authorizer.cognito_authorizer
  ]
}

resource "aws_apigatewayv2_route" "recipes_get_by_id" {
  count = var.recipe_service_state_key != "" ? 1 : 0

  api_id             = aws_apigatewayv2_api.api_gateway.id
  route_key          = "GET /api/recipes/{recipeId}"
  target             = "integrations/${aws_apigatewayv2_integration.recipe_service[0].id}"
  authorization_type = local.route_authorization_type
  authorizer_id      = local.route_authorizer_id

  depends_on = [
    aws_apigatewayv2_integration.recipe_service,
    aws_apigatewayv2_authorizer.cognito_authorizer
  ]
}

resource "aws_apigatewayv2_route" "recipes_put" {
  count = var.recipe_service_state_key != "" ? 1 : 0

  api_id             = aws_apigatewayv2_api.api_gateway.id
  route_key          = "PUT /api/recipes/{recipeId}"
  target             = "integrations/${aws_apigatewayv2_integration.recipe_service[0].id}"
  authorization_type = local.route_authorization_type
  authorizer_id      = local.route_authorizer_id

  depends_on = [
    aws_apigatewayv2_integration.recipe_service,
    aws_apigatewayv2_authorizer.cognito_authorizer
  ]
}

resource "aws_apigatewayv2_route" "recipes_delete" {
  count = var.recipe_service_state_key != "" ? 1 : 0

  api_id             = aws_apigatewayv2_api.api_gateway.id
  route_key          = "DELETE /api/recipes/{recipeId}"
  target             = "integrations/${aws_apigatewayv2_integration.recipe_service[0].id}"
  authorization_type = local.route_authorization_type
  authorizer_id      = local.route_authorizer_id

  depends_on = [
    aws_apigatewayv2_integration.recipe_service,
    aws_apigatewayv2_authorizer.cognito_authorizer
  ]
}

resource "aws_apigatewayv2_route" "recipes_names_get" {
  count = var.recipe_service_state_key != "" ? 1 : 0

  api_id             = aws_apigatewayv2_api.api_gateway.id
  route_key          = "GET /api/recipes/names"
  target             = "integrations/${aws_apigatewayv2_integration.recipe_service[0].id}"
  authorization_type = local.route_authorization_type
  authorizer_id      = local.route_authorizer_id

  depends_on = [
    aws_apigatewayv2_integration.recipe_service,
    aws_apigatewayv2_authorizer.cognito_authorizer
  ]
}

resource "aws_apigatewayv2_route" "recipes_search_get" {
  count = var.recipe_service_state_key != "" ? 1 : 0

  api_id             = aws_apigatewayv2_api.api_gateway.id
  route_key          = "GET /api/recipes/search"
  target             = "integrations/${aws_apigatewayv2_integration.recipe_service[0].id}"
  authorization_type = local.route_authorization_type
  authorizer_id      = local.route_authorizer_id

  depends_on = [
    aws_apigatewayv2_integration.recipe_service,
    aws_apigatewayv2_authorizer.cognito_authorizer
  ]
}

# Recipe Generation Service Routes
resource "aws_apigatewayv2_route" "generate_recipes_post" {
  count = var.recipe_generation_service_state_key != "" ? 1 : 0

  api_id             = aws_apigatewayv2_api.api_gateway.id
  route_key          = "POST /api/generate-recipes"
  target             = "integrations/${aws_apigatewayv2_integration.recipe_generation_service[0].id}"
  authorization_type = local.route_authorization_type
  authorizer_id      = local.route_authorizer_id

  depends_on = [
    aws_apigatewayv2_integration.recipe_generation_service,
    aws_apigatewayv2_authorizer.cognito_authorizer
  ]
}
