variable "lambda_functions" {
  description = "Map of AWS Lambda function configurations."
  type = map(object({
    role_name          = string
    handler            = string
    runtime            = string
    timeout            = number
    memory_size        = number
    
    s3_bucket          = string
    s3_key             = string

    layers             = optional(list(string), [])  # Layer names to look up
    environment_vars   = optional(map(string), {})
    tags               = map(string)
    
    vpc_config         = optional(object({
      subnet_ids       = list(string)
      security_group_ids = list(string)
    }))
  }))
}

variable "iam_role_arns" {
  description = "Map of IAM role ARNs (from IAM module)"
  type        = map(string)
}

variable "lambda_layer_arns" {
  description = "Map of Lambda layer ARNs (from Lambda Layer module)"
  type        = map(string)
  default     = {}
}

variable "environment" {
  description = "The environment name (e.g., dev, prod)"
  type        = string
}

variable "default_tags" {
  description = "Common tags to apply to all Lambda resources"
  type        = map(string)
}