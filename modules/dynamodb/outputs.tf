output "table_names" {
  description = "A map of DynamoDB table names keyed by the configuration name."
  value       = { for name, table in aws_dynamodb_table.this : name => table.name }
}

output "table_arns" {
  description = "A map of DynamoDB table ARNs keyed by the configuration name."
  value       = { for name, table in aws_dynamodb_table.this : name => table.arn }
}

output "table_stream_arns" {
  description = "A map of DynamoDB stream ARNs keyed by the configuration name (only if stream is enabled)."
  value       = { for name, table in aws_dynamodb_table.this : name => table.stream_arn }
}