variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-2"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "project1"
}

variable "environment" {
  description = "The environment name (e.g., dev, stage, prod) used for resource tagging and naming."
  type        = string
}

variable "tags" {
  description = "A map of default tags to apply to all resources."
  type        = map(string)
}

variable "vpc_cidr" {
  description = "The CIDR block for the VPC."
  type        = string
}

variable "public_subnet_cidrs" {
  description = "A list of CIDR blocks for the public subnets."
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "A list of CIDR blocks for the private subnets."
  type        = list(string)
}

variable "enable_nat_gateway" {
  description = "Controls whether NAT Gateways should be provisioned."
  type        = bool
}

variable "enable_flow_logs" {
  description = "Controls whether VPC Flow Logs should be enabled."
  type        = bool
}

variable "flow_logs_retention_days" {
  description = "The number of days to retain flow logs in CloudWatch."
  type        = number
}

variable "flow_logs_traffic_type" {
  description = "The type of traffic to log (ACCEPT, REJECT, or ALL)."
  type        = string
}

variable "iam_roles" {
  description = "List of IAM role configurations required by the application."
  type = list(object({
    name                = string
    description         = string
    principal           = string # e.g., "lambda.amazonaws.com"
    tags                = map(string)
    managed_policy_arns = optional(list(string), []) # Managed policy ARNs to attach
    inline_policies     = optional(map(string), {})  # Map of policy_name: policy_json
  }))
}

variable "kms_keys" {
  description = "Map of KMS key configurations."
  type = map(object({
    description             = string
    key_usage               = string
    deletion_window_in_days = number
    tags                    = map(string)
  }))
}

variable "s3_buckets" {
  description = "Map of S3 bucket configurations."
  type = map(object({
    bucket_name = string,
    is_public   = bool,
    tags        = map(string)
  }))
}

variable "dynamodb_tables" {
  description = "Map of DynamoDB table configurations."
  type = map(object({
    name           = string
    hash_key       = string
    read_capacity  = number
    write_capacity = number
    attributes     = list(object({ name = string, type = string }))
    tags           = map(string)

    # Optional Table Configuration
    range_key        = optional(string)
    billing_mode     = optional(string, "PROVISIONED")
    stream_enabled   = optional(bool, false)
    stream_view_type = optional(string)
    enable_pitr      = optional(bool, false)

    global_secondary_indexes = optional(list(object({
      name            = string
      hash_key        = string
      range_key       = optional(string)
      projection_type = string
      read_capacity   = number
      write_capacity  = number
    })), [])

    # Autoscaling Configuration
    enable_autoscaling       = optional(bool, false)
    autoscaling_read_min     = optional(number, 1)
    autoscaling_read_max     = optional(number, 100)
    autoscaling_write_min    = optional(number, 1)
    autoscaling_write_max    = optional(number, 100)
    autoscaling_target_value = optional(number, 70)
  }))
}

variable "sqs_queues" {
  description = "Map of SQS queue configurations."
  type = map(object({
    name                        = string
    delay_seconds               = number
    message_retention_seconds   = number
    tags                        = map(string)
    max_message_size            = optional(number, 262144)
    receive_wait_time_seconds   = optional(number, 0)
    visibility_timeout_seconds  = optional(number, 30)
    fifo_queue                  = optional(bool, false)
    content_based_deduplication = optional(bool, false)
  }))
}

#variable "sns_topics" {
#  description = "Map of SNS topic configurations."
#  type = map(object({
#    topic_name = string
#    tags       = map(string)
#    subscriptions = list(object({
#      protocol = string
#      endpoint = string
#    }))
#  }))
#}

variable "secrets_configs" {
  description = "Map of Secrets Manager configurations."
  type = map(object({
    name                 = string
    description          = string
    tags                 = map(string)
    kms_key_id           = optional(string)
    initial_secret_value = optional(string)
  }))
}

variable "cognito_pools" {
  description = "Map of Cognito User Pool configurations"
  type        = any
  default     = {}
}

variable "glue_jobs" {
  description = "Map of AWS Glue Job configurations."
  type = map(object({
    name              = string
    role_name         = string
    script_location   = string
    description       = string
    command_name      = string
    worker_type       = string
    number_of_workers = number
    tags              = map(string)
  }))
}

variable "elasticache_clusters" {
  description = "Map of ElastiCache cluster configurations"
  type        = map(any)
  default     = {}
}

variable "cloudfront_configs" {
  description = "Map of CloudFront distribution configurations"
  type        = any
  default     = {}
}

variable "lambda_layers" {
  description = "Map of Lambda layers and their configurations."
  type = map(object({
    filename                 = string
    description              = string
    compatible_runtimes      = list(string)
    compatible_architectures = list(string)
  }))
  default = {}
}

variable "lambda_functions" {
  description = "Map of AWS Lambda function configurations."
  type = map(object({
    role_name        = string
    handler          = string
    runtime          = string
    timeout          = number
    memory_size      = number
    s3_bucket        = string
    s3_key           = string
    layers           = optional(list(string), [])
    environment_vars = optional(map(string), {})
    tags             = map(string)
    vpc_config = optional(object({
      subnet_ids         = list(string)
      security_group_ids = list(string)
    }))
  }))
}

variable "api_gateways" {
  description = "Map of API Gateway REST API configurations"
  type = any
  default = {}
}
