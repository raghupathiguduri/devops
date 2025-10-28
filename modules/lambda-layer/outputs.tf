output "arn" {
  description = "ARNs of the Lambda layers"
  value       = { for k, v in aws_lambda_layer_version.this : k => v.arn }
}

output "version" {
  description = "Versions of the Lambda layers"
  value       = { for k, v in aws_lambda_layer_version.this : k => v.version }
}

output "layer_arns" {
  description = "Map of layer names to their ARNs"
  value       = { for k, v in aws_lambda_layer_version.this : k => v.arn }
}