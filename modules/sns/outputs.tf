output "sns_topic_arns" {
  description = "Map of SNS Topic ARNs keyed by the configuration name."
  value       = { for name, topic in aws_sns_topic.topics : name => topic.arn }
}