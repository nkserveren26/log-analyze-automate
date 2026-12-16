output "api_endpoint" {
  description = "Backlog webhook endpoint"
  value = "${aws_apigatewayv2_api.api.api_endpoint}/backlog/${random_password.webhook_secret.result}"
  sensitive = true
}

output "receiver_lambda_name" {
  value = aws_lambda_function.receiver.function_name
}

output "analyzer_lambda_name" {
  value = aws_lambda_function.analyzer.function_name
}
