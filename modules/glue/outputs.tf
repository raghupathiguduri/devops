output "glue_job_names" {
  description = "Map of Glue job names"
  value       = { for k, v in aws_glue_job.this : k => v.name }
}

output "glue_job_arns" {
  description = "Map of Glue job ARNs"
  value       = { for k, v in aws_glue_job.this : k => v.arn }
}