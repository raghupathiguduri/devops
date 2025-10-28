output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnet_id" {
  value = module.vpc.public_subnet_id
}

output "private_subnet_id" {
  value = module.vpc.private_subnet_id
}

output "ec2_instance_id" {
  value = module.ec2.instance_id
}

output "s3_bucket_id" {
  value = module.s3.bucket_id
}

output "eks_cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "cloudfront_distribution_id" {
  value = module.cloudfront.distribution_id
}

output "sns_topic_arn" {
  value = module.sns.topic_arn
}

output "cognito_user_pool_id" {
  value = module.cognito.user_pool_id
}

output "elasticache_cluster_id" {
  value = module.elasticache.cluster_id
}

output "lambda_function_arn" {
  value = module.lambda.function_arn
}

