output "secret_names" {
  description = "A map of Secret names keyed by the configuration name."
  value       = { for name, secret in aws_secretsmanager_secret.secret : name => secret.name }
}

output "secret_arns" {
  description = "A map of Secret ARNs keyed by the configuration name."
  value       = { for name, secret in aws_secretsmanager_secret.secret : name => secret.arn }
}