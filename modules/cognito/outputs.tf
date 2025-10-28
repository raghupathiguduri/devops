output "user_pool_id" {
  description = "The ID of the created Cognito User Pool."
  value       = aws_cognito_user_pool.pool.id
}

output "user_pool_arn" {
  description = "The ARN of the created Cognito User Pool."
  value       = aws_cognito_user_pool.pool.arn
}

output "app_client_ids" {
  description = "Map of all App Client IDs created for the User Pool, keyed by client name."
  value       = { for name, client in aws_cognito_user_pool_client.clients : name => client.id }
}