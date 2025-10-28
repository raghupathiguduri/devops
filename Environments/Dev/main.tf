# Environment-specific configuration and module calls

terraform {

  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  #backend "s3" {
  #  bucket         = "frontm-terraform-state-dev"
  #  key            = "dev/terraform.tfstate"
  #  region         = "us-east-2"
  #  encrypt        = true
  #  use_lockfile   = true
  #}
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = var.environment
      ManagedBy   = "Terraform"
      Project     = var.project_name
    }
  }
}

# -----------------------------------------------------------------------------
# STEP 1: FOUNDATION (VPC, IAM)
# -----------------------------------------------------------------------------
data "aws_region" "current" {}
module "vpc" {
  source = "../../modules/vpc"
  # Variables for YOUR custom VPC module:
  vpc_cidr                 = var.vpc_cidr
  environment              = var.environment
  tags                     = var.tags
  public_subnet_cidrs      = var.public_subnet_cidrs
  private_subnet_cidrs     = var.private_subnet_cidrs
  enable_nat_gateway       = var.enable_nat_gateway
  enable_flow_logs         = var.enable_flow_logs
  flow_logs_retention_days = var.flow_logs_retention_days
  flow_logs_traffic_type   = var.flow_logs_traffic_type
}

module "iam" {
  source    = "../../modules/iam"
  iam_roles = var.iam_roles
}

# -----------------------------------------------------------------------------
# STEP 2: SECURITY & STORAGE (KMS, S3, Secrets Manager)
# -----------------------------------------------------------------------------
module "kms" {
  source      = "../../modules/kms"
  kms_keys    = var.kms_keys
  default_tags = var.tags
}

module "s3" {
  source     = "../../modules/s3"
  s3_buckets = var.s3_buckets
  default_tags = var.tags
}

module "secrets_manager" {
  source          = "../../modules/secrets-manager"
  secrets_configs = var.secrets_configs
  default_tags = var.tags
}


# -----------------------------------------------------------------------------
# STEP 3: CORE DATA/MESSAGING (DynamoDB, SQS)
# -----------------------------------------------------------------------------
module "dynamodb" {
  source          = "../../modules/dynamodb"
  dynamodb_tables = var.dynamodb_tables
  default_tags = var.tags
}

module "sqs" {
  source     = "../../modules/sqs"
  sqs_queues = var.sqs_queues
  default_tags = var.tags
}

#module "sns" {
#  source      = "../../modules/sns"
#  sns_topics  = var.sns_topics
#  account_id  = data.aws_caller_identity.current.account_id # Use a data source for account_id
#  default_tags = var.tags
#}

module "elasticache" {
  source = "../../modules/elasticache"
  elasticache_clusters = {
    for k, v in var.elasticache_clusters : k => merge(v, {
      subnet_ids = module.vpc.private_subnet_ids
    })
  }
  
  default_tags = var.tags
}

# Data source for account ID
data "aws_caller_identity" "current" {}

# -----------------------------------------------------------------------------
# STEP 4: DYNAMIC REFERENCE MAPS (Collect ALL ARNs/URLs/Names)
# -----------------------------------------------------------------------------
#locals {
#  reference_maps = {
#    iam_arns      = module.iam.role_arns
#    sqs_urls      = module.sqs.sqs_queue_urls
#    s3_names      = module.s3.s3_bucket_ids
#    kms_arns      = module.kms.kms_key_arns
#    secrets_arns  = module.secrets_manager.secret_arns
#    dynamodb_arns = module.dynamodb.table_arns
#    sns_arns      = module.sns.sns_topic_arns
#  }
#}

# -----------------------------------------------------------------------------
# STEP 5: APPLICATION LOGIC (Lambda, Glue, Step Functions)
# -----------------------------------------------------------------------------
module "lambda_layers" {
  source = "../../modules/lambda-layer"
  lambda_layers = var.lambda_layers
}

locals {
  default_role_name          = "FrontMLambdaWithInvoke"
  dynamodb_trigger_role_name = "FrontMLambdaWithInvoke"
  default_runtime            = "nodejs20.x"
  default_handler            = "index.handler"
}

module "lambda" {
  source            = "../../modules/lambda"
  lambda_functions  = var.lambda_functions
  iam_role_arns     = module.iam.role_arns
  lambda_layer_arns = module.lambda_layers.layer_arns
  environment       = var.environment
  default_tags      = var.tags

  depends_on = [
    module.lambda_layers,
    module.iam
  ]
  
}

module "glue" {
  source = "../../modules/glue"

  glue_jobs = {
    for k, v in var.glue_jobs : k => merge(v, {
      role_arn = module.iam.role_arns[v.role_name]
    })
  }
  
  tags = var.tags
}

# -----------------------------------------------------------------------------
# STEP 6: ENTRY POINTS (Cognito, API Gateway)
# -----------------------------------------------------------------------------
module "cognito" {
  source              = "../../modules/cognito"
  cognito_pool_config = var.cognito_pools["FrontMUserPool"]
  default_tags         = var.tags
}

module "api_gateway" {
  source               = "../../modules/api_gateway"
  api_gateways         = var.api_gateways
  lambda_function_arns = module.lambda.lambda_function_arns
  aws_region           = var.aws_region
  default_tags         = var.tags
}

# -----------------------------------------------------------------------------
# STEP 7: EXTERNAL/CDN (Cloudfront)
# -----------------------------------------------------------------------------
module "cloudfront" {
  source             = "../../modules/cloudfront"
  cdn_distributions = var.cloudfront_configs
  s3_bucket_outputs  = module.s3.s3_bucket_info
  default_tags      = var.tags
}
