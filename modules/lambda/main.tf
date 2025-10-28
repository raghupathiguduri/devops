######################
# Lambda Function Resources
######################
resource "aws_lambda_function" "functions" {
  for_each = var.lambda_functions

  function_name = each.key
  role          = var.iam_role_arns[each.value.role_name]
  handler       = each.value.handler
  runtime       = each.value.runtime
  timeout       = each.value.timeout
  memory_size   = each.value.memory_size

  s3_bucket = each.value.s3_bucket
  s3_key    = each.value.s3_key

  # Resolve layer names to ARNs using the passed-in map
  layers = [
    for layer_name in each.value.layers :
    var.lambda_layer_arns[layer_name]
  ]

  dynamic "vpc_config" {
    for_each = each.value.vpc_config != null ? [each.value.vpc_config] : []
    content {
      subnet_ids         = vpc_config.value.subnet_ids
      security_group_ids = vpc_config.value.security_group_ids
    }
  }

  environment {
    variables = merge(
      each.value.environment_vars,
      { ENVIRONMENT = var.environment }
    )
  }

  tags = merge(
    var.default_tags,
    each.value.tags,
    {
      Name        = each.key
      Environment = var.environment
    }
  )

  lifecycle {
    ignore_changes = [
      s3_key,
      s3_object_version,
      filename,
      source_code_hash
    ]
  }
}