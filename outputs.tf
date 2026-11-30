output "table_name" {
  description = "Name of the DynamoDB table"
  value       = aws_dynamodb_table.entries.name
}

output "table_arn" {
  description = "ARN (unique ID) of the table"
  value       = aws_dynamodb_table.entries.arn
}
output "api_url" {
  description = "Public URL of the API"
  value       = aws_apigatewayv2_api.api.api_endpoint
}