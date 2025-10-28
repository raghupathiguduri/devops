output "cdn_domain_names" {
  description = "Map of CloudFront distribution domain names."
  value       = { for k, v in aws_cloudfront_distribution.cdn : k => v.domain_name }
}

output "cdn_ids" {
  description = "Map of CloudFront distribution IDs."
  value       = { for k, v in aws_cloudfront_distribution.cdn : k => v.id }
}