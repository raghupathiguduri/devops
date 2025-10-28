########################################
# Local Maps to Flatten Resources/Methods
########################################
locals {
  # Flattens all resources across all APIs (Two levels deep)
  all_api_resources = merge([
    for api_key, api in var.api_gateways : {
      for res_key, res in api.resources :
      "${api_key}-${res_key}" => {
        api_key      = api_key
        config       = res
        resource_key = res_key
      }
    }
  ]...)

  # Flattens all methods across all resources (Three levels deep)
  all_api_methods = merge(flatten([
    for api_key, api in var.api_gateways : [
      for res_key, res in api.resources : {
        for method_key, method in res.methods :
        "${api_key}-${res_key}-${method_key}" => {
          api_key      = api_key
          resource_key = res_key
          method_key   = method_key
          config       = method
        }
      }
    ]
  ])...)
}

######################
# 1. REST API
######################
resource "aws_api_gateway_rest_api" "api" {
  for_each = var.api_gateways

  name        = each.key # Use the map key as the resource name
  description = each.value.description

  endpoint_configuration {
    types = [lookup(each.value, "endpoint_type", "REGIONAL")]
  }
  
  tags = merge(
    var.default_tags,
    each.value.tags
  )
}

######################
# 2. API Resources (Paths)
######################
######################
# 2a. Root-Level API Resources (no parent)
######################
resource "aws_api_gateway_resource" "root_resource" {
  for_each = {
    for k, v in local.all_api_resources : k => v
    if lookup(v.config, "parent_resource_key", null) == null
  }

  rest_api_id = aws_api_gateway_rest_api.api[each.value.api_key].id
  parent_id   = aws_api_gateway_rest_api.api[each.value.api_key].root_resource_id
  path_part   = each.value.config.path_part
}

locals {
  all_resources = merge(
    aws_api_gateway_resource.root_resource,
    aws_api_gateway_resource.child_resource
  )
}

######################
# 2b. Child API Resources (with parent)
######################
resource "aws_api_gateway_resource" "child_resource" {
  for_each = {
    for k, v in local.all_api_resources : k => v
    if lookup(v.config, "parent_resource_key", null) != null
  }

  rest_api_id = aws_api_gateway_rest_api.api[each.value.api_key].id
  parent_id   = aws_api_gateway_resource.root_resource["${each.value.api_key}-${each.value.config.parent_resource_key}"].id
  path_part   = each.value.config.path_part
}

######################
# 3. API Methods
######################
resource "aws_api_gateway_method" "method" {
  for_each = local.all_api_methods

  rest_api_id   = aws_api_gateway_rest_api.api[each.value.api_key].id
  resource_id   = local.all_resources["${each.value.api_key}-${each.value.resource_key}"].id  # Changed
  http_method   = each.value.method_key
  authorization = lookup(each.value.config, "authorization", "NONE")
  authorizer_id = lookup(each.value.config, "authorizer_id", null) 
}

######################
# 4. API Integrations (Mapping to Lambda/HTTP)
######################
resource "aws_api_gateway_integration" "integration" {
  for_each = local.all_api_methods

  rest_api_id = aws_api_gateway_rest_api.api[each.value.api_key].id
  resource_id = local.all_resources["${each.value.api_key}-${each.value.resource_key}"].id  # Changed
  http_method = each.value.method_key
  
  type                    = each.value.config.integration.type
  integration_http_method = each.value.config.integration.integration_http_method
  
  uri = each.value.config.integration.uri != null ? each.value.config.integration.uri : (
    each.value.config.integration.lambda_function_name != null ?
    "arn:aws:apigateway:${var.aws_region}:lambda:path/2015-03-31/functions/${var.lambda_function_arns[each.value.config.integration.lambda_function_name]}/invocations" :
    null
  )
}

######################
# 5. Deployment and Stage
######################
resource "aws_api_gateway_deployment" "deployment" {
  for_each = var.api_gateways

  rest_api_id = aws_api_gateway_rest_api.api[each.key].id
  
  # Trigger redeployment on any method or integration change
  triggers = {
    redeployment = sha1(jsonencode([
      aws_api_gateway_resource.root_resource,
      aws_api_gateway_resource.child_resource,
      aws_api_gateway_method.method,
      aws_api_gateway_integration.integration
    ]))
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_api_gateway_stage" "stage" {
  for_each = var.api_gateways
  
  deployment_id = aws_api_gateway_deployment.deployment[each.key].id
  rest_api_id   = aws_api_gateway_rest_api.api[each.key].id
  stage_name    = each.value.stage_name
}

######################
# 6. Lambda Permissions (Allow API GW to invoke Lambda)
######################
resource "aws_lambda_permission" "apigw_lambda" {
  # Iterate over methods that integrate with a Lambda function (AWS_PROXY)
  for_each = {
    for k, v in local.all_api_methods : k => v
    if v.config.integration.type == "AWS_PROXY" && v.config.integration.uri != null
  }

  statement_id  = "AllowAPIGatewayInvoke-${each.key}"
  action        = "lambda:InvokeFunction"
  # function_name must be the Lambda name or ARN (without version/alias)
  # The URI often contains the execution ARN, which we must parse/trim for the function_name field
  function_name = trimsuffix(split(":", each.value.config.integration.uri)[7], "*")
  principal     = "apigateway.amazonaws.com"
  
  # source_arn limits invocation to the specific API Gateway execution
  source_arn = "${aws_api_gateway_rest_api.api[each.value.api_key].execution_arn}/*/*"
}
