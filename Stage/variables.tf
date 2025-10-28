variable "aws_region" {
  description = "AWS region"
  default     = "us-west-2"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet"
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "CIDR block for the private subnet"
  default     = "10.0.2.0/24"
}

variable "availability_zone" {
  description = "Availability Zone"
  default     = "us-west-2a"
}

variable "ami_id" {
  description = "AMI ID for the EC2 instance"
  default     = "ami-0c55b159cbfafe1f0" # Example AMI
}

variable "instance_type" {
  description = "EC2 Instance Type"
  default     = "t2.micro"
}

variable "s3_bucket_name" {
  description = "S3 bucket name"
  default     = "my-unique-bucket-name"
}

variable "eks_cluster_name" {
  description = "EKS Cluster Name"
  default     = "my-eks-cluster"
}

variable "sns_topic_name" {
  description = "SNS topic name"
  default     = "my-sns-topic"
}

variable "user_pool_name" {
  description = "Cognito User Pool Name"
  default     = "my-user-pool"
}

variable "identity_pool_name" {
  description = "Cognito Identity Pool Name"
  default     = "my-identity-pool"
}

variable "elasticache_cluster_id" {
  description = "ElastiCache cluster ID"
  default     = "my-elasticache-cluster"
}

variable "elasticache_node_type" {
  description = "ElastiCache node type"
  default     = "cache.t3.micro"
}

variable "elasticache_num_nodes" {
  description = "Number of ElastiCache nodes"
  default     = 1
}

variable "dynamodb_table_name" {
  description = "DynamoDB table name"
  default     = "my-dynamodb-table"
}

variable "dynamodb_hash_key" {
  description = "DynamoDB hash key"
  default     = "id"
}

variable "kms_key_name" {
  description = "KMS key name"
  default     = "my-kms-key"
}

variable "lambda_function_name" {
  description = "Name of the Lambda function"
  default     = "my_lambda_function"
}

variable "lambda_handler" {
  description = "Handler for the Lambda function"
  default     = "index.handler"  # Update according to your code
}

variable "lambda_runtime" {
  description = "Runtime for the Lambda function"
  default     = "nodejs14.x"  # Update according to your code
}
