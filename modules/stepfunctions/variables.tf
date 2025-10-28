variable "step_functions" {
  description = "Map of Step Function state machine configurations."
  type = map(object({
    role_arn   = string        # Execution role ARN
    definition = string        # Amazon States Language (ASL) definition
    tags       = map(string)
    type       = optional(string, "STANDARD") # STANDARD or EXPRESS
  }))
}

variable "default_tags" {
  description = "Common tags to apply to all Step Function resources."
  type        = map(string)
}