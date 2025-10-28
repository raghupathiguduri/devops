variable "iam_roles" {
  description = "A list of IAM role definitions, including inline and managed policies."
  type = list(object({
    name                = string
    description         = string
    principal           = string # e.g., "lambda.amazonaws.com"
    tags                = map(string)
    managed_policy_arns = list(string)
    inline_policies     = map(string) # Map of policy_name: policy_document (JSON string)
  }))
}

variable "default_tags" {
  description = "Common tags for IAM roles"
  type        = map(string)
  default     = {}
}
