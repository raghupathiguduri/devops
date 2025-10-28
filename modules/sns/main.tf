######################
# SNS Topic Resources
######################

resource "aws_sns_topic" "topics" {
  for_each = var.sns_topics

  name = each.value.topic_name
  tags = merge(
    var.default_tags,
    each.value.tags
  )
}

# Attach default policy to SNS Topics
resource "aws_sns_topic_policy" "topics" {
  for_each = aws_sns_topic.topics

  arn    = each.value.arn
  policy = jsonencode({
    Version = "2008-10-17"
    Id      = "__default_policy_ID"
    Statement = [
      {
        Sid       = "__default_statement_ID"
        Effect    = "Allow"
        Principal = { "AWS" = "*" }
        Action = [
          "SNS:Publish",
          "SNS:RemovePermission",
          "SNS:SetTopicAttributes",
          "SNS:DeleteTopic",
          "SNS:ListSubscriptionsByTopic",
          "SNS:GetTopicAttributes",
          "SNS:AddPermission",
          "SNS:Subscribe"
        ]
        Resource = each.value.arn
        Condition = {
          StringEquals = {
            # The current account ID is used as SourceOwner in the default policy
            "AWS:SourceOwner" = var.account_id 
          }
        }
      }
    ]
  })
}

# Create Subscriptions for each topic
resource "aws_sns_topic_subscription" "subscriptions" {
  # The complex key ensures each subscription is unique: 
  # "{topic_name}-{protocol}-{index}"
  for_each = {
    for k, topic in var.sns_topics :
    k => [
      for i, sub in topic.subscriptions : 
      {
        topic_key = k
        protocol  = sub.protocol
        endpoint  = sub.endpoint
      }
    ]
    # Flatten the list of lists into a single list of objects
    # This is done to create a unique key for each subscription resource
  }

  topic_arn = aws_sns_topic.topics[each.value.topic_key].arn
  protocol  = each.value.protocol
  endpoint  = each.value.endpoint
}
