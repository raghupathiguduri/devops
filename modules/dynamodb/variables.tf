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
    range_key      = optional(string)
    billing_mode   = optional(string, "PROVISIONED")
    stream_enabled = optional(bool, false)
    stream_view_type = optional(string)
    enable_pitr    = optional(bool, false)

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
    autoscaling_target_value = optional(number, 70) # Target utilization percentage
  }))
}

variable "default_tags" {
  description = "Common tags to apply to all DynamoDB resources."
  type        = map(string)
}
