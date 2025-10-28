variable "sqs_queues" {
  description = "Map of SQS queue configurations."
  type = map(object({
    name                       = string
    delay_seconds              = number
    message_retention_seconds  = number
    tags                       = map(string)
    
    # Standard SQS options (now required fields)
    max_message_size           = optional(number, 262144) # Default to 256 KB
    receive_wait_time_seconds  = optional(number, 0)     # Default to 0 (short polling)
    visibility_timeout_seconds = optional(number, 30)    # Default to 30 seconds
    
    # FIFO options
    fifo_queue                   = optional(bool, false)
    content_based_deduplication = optional(bool, false)
  }))
}

variable "default_tags" {
  description = "Common tags to apply to all SQS resources."
  type        = map(string)
}