# 1. The API itself (the front door)
resource "aws_apigatewayv2_api" "api" {
  name          = "${var.project}-${var.environment}-api"
  protocol_type = "HTTP"
}

# 2. Connect the front door to your Lambda
resource "aws_apigatewayv2_integration" "lambda" {
  api_id                 = aws_apigatewayv2_api.api.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.api.invoke_arn
  payload_format_version = "2.0"
}

# 3. A route: "when someone visits GET /test, send it to the Lambda"
resource "aws_apigatewayv2_route" "add_entry" {
  api_id    = aws_apigatewayv2_api.api.id
  route_key = "POST /customers/{customer_id}/entries"
  target    = "integrations/${aws_apigatewayv2_integration.lambda.id}"
}

resource "aws_apigatewayv2_route" "list_entries" {
  api_id    = aws_apigatewayv2_api.api.id
  route_key = "GET /customers/{customer_id}/entries"
  target    = "integrations/${aws_apigatewayv2_integration.lambda.id}"
}

# 4. Publish it (a stage), updating automatically
resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.api.id
  name        = "$default"
  auto_deploy = true
}

# 5. Give API Gateway permission to run the Lambda
resource "aws_lambda_permission" "api" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.api.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.api.execution_arn}/*/*"
}