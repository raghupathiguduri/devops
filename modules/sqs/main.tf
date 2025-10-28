######################
# SQS Queue Resources
######################
resource "aws_sqs_queue" "queue" {
  for_each = var.sqs_queues

  name                       = each.value.name
  delay_seconds              = each.value.delay_seconds
  max_message_size           = each.value.max_message_size
  message_retention_seconds  = each.value.message_retention_seconds
  receive_wait_time_seconds  = each.value.receive_wait_time_seconds
  visibility_timeout_seconds = each.value.visibility_timeout_seconds

  # FIFO configuration (uses lookup to handle standard queues gracefully)
  fifo_queue                   = lookup(each.value, "fifo_queue", false)
  content_based_deduplication = lookup(each.value, "content_based_deduplication", false)

  tags = merge(
    var.default_tags,
    each.value.tags
  )
}
