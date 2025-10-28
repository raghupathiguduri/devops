output "s3_bucket_ids" {
  description = "Map of S3 bucket IDs (names) keyed by the configuration name."
  value       = { for name, bucket in aws_s3_bucket.bucket : name => bucket.id }
}

output "s3_bucket_arns" {
  description = "Map of S3 bucket ARNs keyed by the configuration name."
  value       = { for name, bucket in aws_s3_bucket.bucket : name => bucket.arn }
}

output "s3_bucket_regional_domain_names" {
  description = "Map of S3 bucket regional domain names, used for CloudFront origins."
  value       = { for name, bucket in aws_s3_bucket.bucket : name => bucket.bucket_regional_domain_name }
}

output "s3_bucket_info" {
  description = "A consolidated map containing the name, ARN, and regional domain name for all created buckets, keyed by the configuration name."
  value = {
    for name, bucket in aws_s3_bucket.bucket : name => {
      bucket_name               = bucket.id
      bucket_arn                = bucket.arn
      bucket_regional_domain_name = bucket.bucket_regional_domain_name
    }
  }
}