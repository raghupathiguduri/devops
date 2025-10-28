provider "aws" {
  region = var.aws_region
}

# VPC Module
module "vpc" {
  source              = "./../modules/vpc"
  vpc_cidr           = var.vpc_cidr
  public_subnet_cidr = var.public_subnet_cidr
  private_subnet_cidr = var.private_subnet_cidr
  availability_zone   = var.availability_zone
}

# EC2 Module
module "ec2" {
  source        = "./../modules/ec2"
  ami_id       = var.ami_id
  instance_type = var.instance_type
  subnet_id     = module.vpc.public_subnet_id
}

# S3 Module
module "s3" {
  source        = "./../modules/s3"
  s3_bucket_name = var.s3_bucket_name
}

# EKS Module
module "eks" {
  source             = "./../modules/eks"
  cluster_name       = var.eks_cluster_name
  subnet_ids         = [module.vpc.private_subnet_id]
}

# CloudFront Module
module "cloudfront" {
  source               = "./../modules/cloudfront"
  s3_bucket_domain_name = module.s3.bucket_domain_name
}

# SNS Module
module "sns" {
  source     = "./../modules/sns"
  topic_name = var.sns_topic_name
}

# Cognito Module
module "cognito" {
  source             = "./../modules/cognito"
  user_pool_name     = var.user_pool_name
}

# ElastiCache Module
module "elasticache" {
  source            = "./../modules/elasticache"
  cluster_id       = var.elasticache_cluster_id
}

# DynamoDB Module
module "dynamodb" {
  source         = "./../modules/dynamodb"
  table_name     = var.dynamodb_table_name
}

# KMS Module
module "kms" {
  source     = "./../modules/kms"
  key_name   = var.kms_key_name
}

module "lambda" {
  source      = "./../modules/lambda"
  function_name = var.lambda_function_name
  handler     = var.lambda_handler
  runtime     = var.lambda_runtime
  s3_bucket   = module.s3.bucket_id
  s3_key      = "lambda_code.zip"  # Update with your deployment package key
}
