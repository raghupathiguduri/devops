variable "sns_topics" {
  description = "A map of SNS topic configurations."
  type = map(object({
    topic_name = string
    tags       = map(string)
    subscriptions = list(object({
      protocol = string # e.g., "email", "sqs", "lambda"
      endpoint = string # e.g., "user@example.com" or an ARN
      # You can add raw_message_delivery = optional(bool, false) if needed
    }))
  }))
}

variable "account_id" {
  description = "The AWS Account ID, needed for the default topic policy."
  type        = string
}

variable "default_tags" {
  description = "Common tags to apply to all SNS resources."
  type        = map(string)
}
