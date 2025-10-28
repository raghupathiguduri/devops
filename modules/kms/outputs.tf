output "kms_key_ids" {
  description = "A map of KMS Key IDs keyed by the configuration name."
  value       = { for name, key in aws_kms_key.keys : name => key.key_id }
}

output "kms_key_arns" {
  description = "A map of KMS Key ARNs keyed by the configuration name."
  value       = { for name, key in aws_kms_key.keys : name => key.arn }
}