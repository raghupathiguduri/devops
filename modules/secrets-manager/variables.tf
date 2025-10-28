variable "secrets_configs" {
  description = "Map of Secrets Manager configurations."
  type = map(object({
    name                 = string
    description          = string
    tags                 = map(string)
    # Optional fields
    kms_key_id           = optional(string)
    initial_secret_value = optional(string)
  }))
}

variable "default_tags" {
  description = "Common tags to apply to all Secrets Manager resources."
  type        = map(string)
}