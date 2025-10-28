######################
# DynamoDB Table Resources
######################

resource "aws_dynamodb_table" "this" {
  for_each = var.dynamodb_tables

  name           = each.value.name
  billing_mode   = lookup(each.value, "billing_mode", "PROVISIONED")
  read_capacity  = each.value.read_capacity
  write_capacity = each.value.write_capacity
  hash_key       = each.value.hash_key
  range_key      = lookup(each.value, "range_key", null) # Optional

  dynamic "attribute" {
    for_each = each.value.attributes
    content {
      name = attribute.value.name
      type = attribute.value.type
    }
  }

  dynamic "global_secondary_index" {
    for_each = lookup(each.value, "global_secondary_indexes", [])
    content {
      name            = global_secondary_index.value.name
      hash_key        = global_secondary_index.value.hash_key
      range_key       = lookup(global_secondary_index.value, "range_key", null)
      projection_type = global_secondary_index.value.projection_type
      read_capacity   = global_secondary_index.value.read_capacity
      write_capacity  = global_secondary_index.value.write_capacity
    }
  }

  stream_enabled   = lookup(each.value, "stream_enabled", false)
  stream_view_type = lookup(each.value, "stream_view_type", null)

  dynamic "point_in_time_recovery" {
    for_each = lookup(each.value, "enable_pitr", false) ? [1] : []
    content {
      enabled = true
    }
  }

  tags = merge(
    var.default_tags,
    each.value.tags,
    {
      "Name" = each.value.name
    }
  )
}

# ---------- AUTOSCALING CONFIGURATION (Applies only to tables with enable_autoscaling=true) ----------

# Define a map of tables that need autoscaling
locals {
  autoscaling_tables = { for k, v in aws_dynamodb_table.this : k => v if lookup(var.dynamodb_tables[k], "enable_autoscaling", false) }
}

resource "aws_appautoscaling_target" "read_target" {
  for_each = local.autoscaling_tables

  max_capacity       = var.dynamodb_tables[each.key].autoscaling_read_max
  min_capacity       = var.dynamodb_tables[each.key].autoscaling_read_min
  resource_id        = "table/${each.value.name}"
  scalable_dimension = "dynamodb:table:ReadCapacityUnits"
  service_namespace  = "dynamodb"
}

resource "aws_appautoscaling_policy" "read_policy" {
  for_each = aws_appautoscaling_target.read_target

  name               = "${var.dynamodb_tables[each.key].name}-read-scaling-policy"
  policy_type        = "TargetTrackingScaling"
  resource_id        = each.value.resource_id
  scalable_dimension = each.value.scalable_dimension
  service_namespace  = each.value.service_namespace

  target_tracking_scaling_policy_configuration {
    target_value = var.dynamodb_tables[each.key].autoscaling_target_value
  }
}

resource "aws_appautoscaling_target" "write_target" {
  for_each = local.autoscaling_tables

  max_capacity       = var.dynamodb_tables[each.key].autoscaling_write_max
  min_capacity       = var.dynamodb_tables[each.key].autoscaling_write_min
  resource_id        = "table/${each.value.name}"
  scalable_dimension = "dynamodb:table:WriteCapacityUnits"
  service_namespace  = "dynamodb"
}

resource "aws_appautoscaling_policy" "write_policy" {
  for_each = aws_appautoscaling_target.write_target

  name               = "${var.dynamodb_tables[each.key].name}-write-scaling-policy"
  policy_type        = "TargetTrackingScaling"
  resource_id        = each.value.resource_id
  scalable_dimension = each.value.scalable_dimension
  service_namespace  = each.value.service_namespace

  target_tracking_scaling_policy_configuration {
    target_value = var.dynamodb_tables[each.key].autoscaling_target_value
  }
}
