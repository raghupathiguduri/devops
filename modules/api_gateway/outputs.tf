output "rest_api_ids" {
  description = "Map of REST API IDs keyed by configuration name."
  value       = { for k, v in aws_api_gateway_rest_api.api : k => v.id }
}

output "rest_api_execution_arns" {
  description = "Map of REST API execution ARNs keyed by configuration name."
  value       = { for k, v in aws_api_gateway_rest_api.api : k => v.execution_arn }
}

output "rest_api_invoke_urls" {
  description = "Map of REST API invoke URLs keyed by configuration name and stage."
  value = { for k, v in aws_api_gateway_stage.stage : k => v.invoke_url }
}
