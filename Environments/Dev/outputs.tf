output "vpc_id" {
  description = "The ID of the main application VPC."
  value       = module.vpc.vpc_id
}

output "iam_role_arns" {
  description = "Map of IAM Role ARNs."
  value       = module.iam.role_arns
}

output "lambda_layer_arns" {
  description = "Map of Lambda layer ARNs"
  value       = module.lambda_layers.layer_arns
}

output "common_libs_layer_arn" {
  description = "ARN for the CommonLibs3Layer version."
  value       = module.lambda_layers.layer_arns["CommonLibs3Layer"]
}

output "lambda_function_arns" {
  description = "Map of Lambda function ARNs."
  value       = module.lambda.lambda_function_arns
}

output "sqs_queue_urls" {
  description = "Map of SQS queue URLs."
  value       = module.sqs.sqs_queue_urls
}

output "cognito_user_pool_id" {
  description = "The ID of the main Cognito User Pool."
  value       = module.cognito.user_pool_id
}

output "cognito_user_pool_arn" {
  description = "Cognito User Pool ARN"
  value       = module.cognito.user_pool_arn
}

output "cognito_app_client_ids" {
  description = "Map of Cognito App Client IDs"
  value       = module.cognito.app_client_ids
}

output "api_gateway_base_urls" {
  description = "Map of API Gateway Invoke URLs, keyed by API name and stage."
  value       = module.api_gateway.rest_api_invoke_urls
}

output "api_gateway_ids" {
  description = "Map of API Gateway REST API IDs"
  value       = module.api_gateway.rest_api_ids
}

output "api_gateway_execution_arns" {
  description = "Map of API Gateway execution ARNs"
  value       = module.api_gateway.rest_api_execution_arns
}

output "cloudfront_domain_names" {
  description = "Map of CloudFront distribution domain names."
  value       = module.cloudfront.cdn_domain_names
}

output "cloudfront_distribution_ids" {
  description = "Map of CloudFront distribution IDs"
  value       = module.cloudfront.cdn_ids
}