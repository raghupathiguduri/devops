output "sqs_queue_urls" {
  description = "A map of SQS queue URLs keyed by the configuration name (used for calling from Lambda)."
  value       = { for name, queue in aws_sqs_queue.queue : name => queue.id }
}

output "sqs_queue_arns" {
  description = "A map of SQS queue ARNs keyed by the configuration name (used for IAM policies)."
  value       = { for name, queue in aws_sqs_queue.queue : name => queue.arn }
}