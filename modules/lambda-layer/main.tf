resource "aws_lambda_layer_version" "this" {
  for_each = var.lambda_layers

  layer_name               = each.key
  filename                 = each.value.filename
  description              = each.value.description
  compatible_runtimes      = each.value.compatible_runtimes
  compatible_architectures = lookup(each.value, "compatible_architectures", ["x86_64"])

  lifecycle {
    ignore_changes = [
      filename,
      source_code_hash
    ]
  }
}
