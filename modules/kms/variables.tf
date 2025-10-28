variable "kms_keys" {
  description = "A map of KMS key configurations."
  type = map(object({
    description             = string
    key_usage               = string
    deletion_window_in_days = number
    tags                    = map(string)
    # Optional attributes
    enable_key_rotation     = optional(bool, true)
    policy                  = optional(string)
  }))
}

variable "default_tags" {
  description = "Common tags to apply to all KMS resources."
  type        = map(string)
}