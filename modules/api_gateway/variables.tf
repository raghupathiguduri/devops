variable "api_gateways" {
  description = "Map of API Gateway configurations."
  type = map(object({
    description = string
    stage_name  = string
    tags        = map(string)
    endpoint_type = optional(string, "REGIONAL") 
    resources = map(object({
      path_part           = string
      parent_resource_key = optional(string)
      methods = map(object({
        authorization = optional(string, "NONE")
        authorizer_id = optional(string) 
        
        integration = object({
          type                      = string
          integration_http_method   = string
          uri                       = optional(string)  # Make it optional
          lambda_function_name      = optional(string) # Add this to reference Lambda
        })
      }))
    }))
  }))
}

variable "lambda_function_arns" {
  description = "Map of Lambda function ARNs"
  type        = map(string)
  default     = {}
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "default_tags" {
  description = "Common tags to apply to all API Gateway resources."
  type        = map(string)
}