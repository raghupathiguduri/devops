# -----------------------------------------------------------------------------
# CORE/ENVIRONMENT VARIABLES
# -----------------------------------------------------------------------------
environment = "dev" 
aws_region = "us-east-2"
tags = {
  Project   = "FrontM",
  ManagedBy = "Terraform",
  Environment = "dev"
} 

# -----------------------------------------------------------------------------
# 1. VPC CONFIGURATIONS (Custom Module Variables)
# -----------------------------------------------------------------------------
vpc_cidr = "10.10.0.0/16" 
public_subnet_cidrs = [
  "10.10.0.0/24", # AZ 1
  "10.10.1.0/24"  # AZ 2
] 
private_subnet_cidrs = [
  "10.10.10.0/24", # AZ 1 (will use NAT 1)
  "10.10.11.0/24"  # AZ 2 (will use NAT 2)
] 
enable_nat_gateway = true 
enable_flow_logs = false 
flow_logs_retention_days = 90 
flow_logs_traffic_type = "ALL" 

# -----------------------------------------------------------------------------
# 2. IAM ROLE CONFIGURATIONS
# -----------------------------------------------------------------------------
iam_roles = [
  {
    name            = "FrontMLambdaWithInvoke", 
    description             = "Single consolidated execution role for all Lambda functions in the new account.", 
    principal               = "lambda.amazonaws.com", 
    tags                    = { Name = "FrontMLambdaWithInvoke" }, 
    
    managed_policy_arns     = [ 
      "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole", 
      "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole", 
      "arn:aws:iam::aws:policy/AWSXRayDaemonWriteAccess",  
      "arn:aws:iam::aws:policy/AmazonDynamoDBFullAccess", 
      "arn:aws:iam::aws:policy/AmazonSQSFullAccess", 
      "arn:aws:iam::aws:policy/AmazonS3FullAccess", 
      "arn:aws:iam::aws:policy/SecretsManagerReadWrite", 
      "arn:aws:iam::aws:policy/AmazonSNSFullAccess", 
    ], 
    
    inline_policies         = {
      FrontMLambdaWithInvoke_policy = <<EOF
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "LambdaInvoke", 
            "Effect": "Allow", 
            "Action": [
                "lambda:InvokeFunction"
            ], 
            "Resource": "*"
        }
    ]
}
EOF
    },
  }, 
]

# -----------------------------------------------------------------------------
# 3. KMS KEY CONFIGURATIONS 
# -----------------------------------------------------------------------------
kms_keys = {
  DefaultKMSKey = {
    description             = "Default KMS key for application data", 
    key_usage               = "ENCRYPT_DECRYPT", 
    deletion_window_in_days = 7, 
    tags                    = { Name = "DefaultKMSKey" } 
  }
}

# -----------------------------------------------------------------------------
# 4. S3 BUCKET CONFIGURATIONS
# -----------------------------------------------------------------------------
s3_buckets = {
  lambda-code-store-bucket = { 
    bucket_name = "frontm-lambda-code-store-1234",  
    is_public   = false,  
    tags = { Name = "LambdaCodeStore" }  
  },
  lambda-layer-store-bucket = { 
    bucket_name = "frontm-lambda-layer-store-1234",  
    is_public   = false,  
    tags = { Name = "LambdaLayerStore" }  
  },
  content-delivery-bucket = { 
    bucket_name = "frontm-content-delivery-1234",  
    is_public   = true, # Public for content delivery/downloads 
    tags = { Name = "ContentDelivery" }  
  },
  static-content-bucket = { 
    bucket_name = "frontm-static-content-1234",  
    is_public   = true, # Public for CloudFront/web access 
    tags = { Name = "StaticContent" }  
  },
  lambda-env-bucket = { 
    bucket_name = "frontm-lambda-env-config-1234",  
    is_public   = false,  
    tags = { Name = "LambdaEnvConfig" }  
  } 
}

# -----------------------------------------------------------------------------
# 5. DYNAMODB TABLE CONFIGURATIONS
# -----------------------------------------------------------------------------
dynamodb_tables = {
  APIParameters = { 
    name = "APIParameters", 
    
    hash_key = "userDomain",  
    read_capacity = 5,  
    write_capacity = 5,  
    attributes = [{ name = "userDomain", type = "S" }], 
    tags = {} # Using empty map for tags here, as you did before. 
  }, 
  AccountHistory = { 
    name = "AccountHistory",  
    hash_key = "userId",  
    read_capacity = 1,  
    write_capacity = 1,  
    attributes = [{ name = "userId", type = "S" }], 
    stream_enabled = true, 
    stream_view_type = "NEW_AND_OLD_IMAGES", 
    enable_pitr = true, 
    # Example of enabling autoscaling for this table
    enable_autoscaling = true, 
    autoscaling_read_max = 50, 
    autoscaling_write_max = 50, 
    tags = {} 
 
  },
  AssetTracker = { 
    name = "AssetTracker",  
    hash_key = "assetId",  
    read_capacity = 1,  
    write_capacity = 1,  
    attributes = [{ name = "assetId", type = "S" }], 
    tags = {} 
  },
  AssetTrackerP3 = { 
    name = "AssetTrackerP3",  
    hash_key = "assetId",  
    read_capacity = 1,  
    write_capacity = 1,  
    attributes = [{ name = "assetId", type = "S" }], 
    tags = {} 
  },
  AuthCredentials = { 
    name = "AuthCredentials",  
    hash_key = "sessionId",  
    read_capacity = 5,  
    write_capacity = 5,  
    attributes = [{ name = "sessionId", type = "S" }], 
    tags = {} 
  },
  BotFarm = { 
    name = "BotFarm",  
    hash_key = "botId",  
    read_capacity = 1,  
    write_capacity = 1,  
    
    attributes = [{ name = "botId", type = "S" }], 
    tags = {} 
  },
  CallRates = { 
    name = "CallRates",  
    hash_key = "isoCountry",  
    read_capacity = 1,  
    write_capacity = 1,  
    attributes = [{ name = "isoCountry", type = "S" }], 
    tags = {} 
  },
  Capabilities = { 
    name = "Capabilities",  
    hash_key = "capabilityName",  
    read_capacity = 5,  
   
    write_capacity = 5,  
    attributes = [{ name = "capabilityName", type = "S" }], 
    tags = {} 
  },
  Channels = { 
    name = "Channels",  
    hash_key = "userDomain",  
    read_capacity = 1,  
    write_capacity = 1,  
    attributes = [{ name = "userDomain", type = "S" }], 
    tags = {} 
  },
  Companies = { 
    name = "Companies",  
    hash_key = "companyId",  
  
    read_capacity = 1,  
    write_capacity = 1,  
    attributes = [{ name = "companyId", type = "S" }], 
    tags = {} 
  },
  DomainVerification = { 
    name = "DomainVerification",  
    hash_key = "verificationCode",  
    read_capacity = 1,  
    write_capacity = 1,  
    attributes = [{ name = "verificationCode", type = "S" }], 
    tags = {} 
  },
  Domains = { 
    name = "Domains",  
 
    hash_key = "userDomain",  
    read_capacity = 1,  
    write_capacity = 1,  
    attributes = [{ name = "userDomain", type = "S" }], 
    tags = {} 
  },
  JobsList = { 
    name = "JobsList",  
    hash_key = "jobId",  
    read_capacity = 1,  
    write_capacity = 1,  
    attributes = [{ name = "jobId", type = "S" }], 
    tags = {} 
  },
  MessageControls = { 
 
    name = "MessageControls",  
    hash_key = "controlId",  
    read_capacity = 1,  
    write_capacity = 1,  
    attributes = [{ name = "controlId", type = "S" }], 
    tags = {} 
  },
  MessageCount = { 
    name = "MessageCount",  
    hash_key = "userId",  
    read_capacity = 1,  
    write_capacity = 1,  
    attributes = [{ name = "userId", type = "S" }], 
    tags = {} 
  },
}

# -----------------------------------------------------------------------------
# 6. SQS QUEUE CONFIGURATIONS
# -----------------------------------------------------------------------------
sqs_queues = {
  BOT_TO_BOT_POLLING_QUEUE = { 
    name                       = "BOT_TO_BOT_POLLING_QUEUE",  
    delay_seconds              = 0,  
    message_retention_seconds  = 345600,  
    max_message_size           = 262144,  
    receive_wait_time_seconds  = 0, 
   
    visibility_timeout_seconds = 30, 
    tags                       = { Name = "BOT_TO_BOT_POLLING_QUEUE" }  
  },
  "fm_ai_business_data.fifo" = { 
    name                       = "fm_ai_business_data.fifo",  
    delay_seconds              = 0,  
    message_retention_seconds  = 345600, 
 
    max_message_size           = 262144,  
    receive_wait_time_seconds  = 0, 
    visibility_timeout_seconds = 30, 
    fifo_queue                   = true,  
    content_based_deduplication = true,  
    tags                       = { Name = "fm_ai_business_data.fifo" }  
  },
  "fm_ai_logging.fifo"       = {  
    name                       = "fm_ai_logging.fifo",  
    delay_seconds              = 0,  
    message_retention_seconds  = 345600,  
    max_message_size           = 262144,  
    receive_wait_time_seconds  = 0, 
    visibility_timeout_seconds = 30, 
    fifo_queue                   = true,  
    content_based_deduplication = true,  
    tags                       = { Name = "fm_ai_logging.fifo" }  
  },
  "fm_js_activity.fifo"      = { 
    name                       = "fm_js_activity.fifo",  
    delay_seconds              = 0,  
    message_retention_seconds  = 345600,  
    max_message_size           = 262144,  
    receive_wait_time_seconds  = 0, 
    visibility_timeout_seconds = 30, 
    fifo_queue                   = true,  
    content_based_deduplication = true,  
    tags                       = { Name = "fm_js_activity.fifo" }  
  },
  "send_email_remainder.fifo" = { 
    name                       = "send_email_remainder.fifo",  
    delay_seconds              = 0,  
    message_retention_seconds  = 86400,  
    max_message_size           = 262144,  
    receive_wait_time_seconds  = 0, 
    visibility_timeout_seconds = 30, 
    fifo_queue                   = true,  
    content_based_deduplication = true,  
    tags                       = { Name = "send_email_remainder.fifo" }  
  },
}

# -----------------------------------------------------------------------------
# 7. SNS TOPIC CONFIGURATIONS (New Section)
# -----------------------------------------------------------------------------
#sns_topics = {
#  CriticalAlerts = {
# 
#    topic_name = "dev-CriticalAlerts", 
#    tags = { Name = "CriticalAlertsTopic" }, 
#    subscriptions = [
#      {
#        protocol = "email", 
#        endpoint = "devops-alerts@example.com" 
#      },
#      {
#        protocol = "sqs", 
#        # Endpoint ARN would reference an SQS queue ARN output from the SQS module
#        endpoint = "arn:aws:sqs:us-east-1:123456789012:BOT_TO_BOT_POLLING_QUEUE"  
#      }
#    ]
#  },
#  GeneralNotifications = {
#    topic_name = "dev-GeneralNotifications", 
#    tags = { Name = "GeneralNotificationsTopic" }, 
#    subscriptions = [
#      {
#        protocol = "lambda", 
#        # Endpoint ARN would reference a Lambda ARN output from the Lambda module
#        endpoint = "arn:aws:lambda:us-east-1:123456789012:function:logger"  
#      }
#    ]
#  }
#}

# -----------------------------------------------------------------------------
# 8. SECRETS MANAGER CONFIGURATIONS 
# -----------------------------------------------------------------------------
secrets_configs = {
  ELASTIC = {
    name                 = "ELASTIC", 
    description          = "Secret for ELASTIC service credentials.", 
    tags                 = { Name = "ELASTIC_SECRET" }, 
    initial_secret_value = "{ \"key\": \"value_for_ELASTIC\" }" 
    },
    
  MONGODB_URI = {
  
    name                 = "MONGODB_URI", 
    description          = "Secret for MONGODB_URI.", 
    tags                 = { Name = "MONGODB_URI_SECRET" }, 
    initial_secret_value = "{ \"uri\": \"mongodb://user:pass@host:port/db\" }" 
    },

  MONGO_DB_ENCRYPTION_USER = {
    name                 = "MONGO_DB_ENCRYPTION_USER", 
    description          = "Secret for MONGO_DB_ENCRYPTION_USER.", 
    tags                 = { Name = "MONGO_DB_ENCRYPTION_USER_SECRET" }, 
    initial_secret_value = "{ \"username\": \"mongo_enc_user\", \"password\": \"enc_pass123\" }" 
    },

  assistant_emma = {
    name                 = "assistant_emma", 
    description          = "Secret for assistant_emma credentials/API key.", 
    tags                 = { Name = "assistant_emma_SECRET" }, 
    initial_secret_value = "{ \"api_key\": \"dummy_emma_key\" }" 
    },

  adminApiKey-Gateway-AG = {
    name                 = "adminApiKey-Gateway-AG", 
    description          = "Secret for adminApiKey-Gateway-AG.", 
    tags                 = { Name = "adminApiKey-Gateway-AG_SECRET" }, 
    initial_secret_value = "{ \"admin_key\": \"dummy_admin_key_ag\" }" 
  }
}


# -----------------------------------------------------------------------------
# 9. COGNITO USER POOL CONFIGURATIONS
# -----------------------------------------------------------------------------
cognito_pools = {
  FrontMUserPool = {
    name                     = "FrontMUserPool" 
    alias_attributes         = ["email"] 
    auto_verified_attributes = ["email"] 
    mfa_configuration        = "OPTIONAL" 
    tags                     = { Name = "FrontMUserAuth" } 
    
    device_configuration = {
      challenge_required_on_new_device      = false 
      device_only_remembered_on_user_prompt = false 
    }

    account_recovery_mechanisms = [
      {
        name     = "verified_email" 
        priority = 1 
      }
 
    ] 

    password_policy = {
      minimum_length                   = 8 
      require_lowercase                = true 
      require_uppercase                = true 
      require_numbers                  = true 
      require_symbols                  = true 
      temporary_password_validity_days = 7 
    }

    admin_create_user_config = {
      allow_admin_create_user_only = false 
      invite_message_template = {
        email_message = "Your username is {username} and temporary password is {####}" 
        email_subject = "Welcome to FrontMUserPool" 
     
      }
    }
    
    verification_message_template = {
      default_email_option = "CONFIRM_WITH_CODE" 
      email_subject        = "Verify your email for MainUserPool" 
    }

    schema_attributes = [
      { attribute_data_type = "String", name = "name", required = true }, 
      { attribute_data_type = "String", name = "email", required = true } 
    ]

    email_configuration = {
      
      email_sending_account = "COGNITO_DEFAULT" 
      from_email_address    = "no-reply@example.com" 
    }
    
    app_clients = {
      WebAppClient = {
        name                          = "WebAppClient" 
        generate_secret               = false 
      
        prevent_user_existence_errors = "ENABLED" 
        explicit_auth_flows           = ["ALLOW_USER_PASSWORD_AUTH", "ALLOW_USER_SRP_AUTH", "ALLOW_REFRESH_TOKEN_AUTH"] 
        refresh_token_validity        = 30 
      }
      MobileAppClient = {
        name                          = "MobileAppClient" 
        
        generate_secret               = false 
        prevent_user_existence_errors = "ENABLED" 
        explicit_auth_flows           = ["ALLOW_USER_PASSWORD_AUTH", "ALLOW_USER_SRP_AUTH", "ALLOW_REFRESH_TOKEN_AUTH"] 
        refresh_token_validity        = 90 
      }
    }
  }
}

# -----------------------------------------------------------------------------
# 9. GLUE JOB CONFIGURATIONS
# -----------------------------------------------------------------------------
glue_jobs = {
  domains_table_mongodb = {
    name                  = "domains_table_mongodb", 
    role_name             = "FrontMLambdaWithInvoke", 
    script_location       = "" 
    description           = "Job to process domains table data to MongoDB", 
    command_name          = "glueetl", 
    worker_type           = "G.1X", 
    number_of_workers     = 5, 
    tags                  = { Name = "domains_table_mongodb" } 
  },
}


# -----------------------------------------------------------------------------
# 10. CLOUDFRONT CONFIGURATIONS
# -----------------------------------------------------------------------------
cloudfront_configs = {
  StaticContentCDN = {
    comment             = "CDN for Static Content Bucket" 
    stage_name          = "production" 
    default_root_object = "index.html" 
    tags                = { Name = "StaticContentCDN" } 
    
    is_ipv6_enabled     = true 
    price_class         = "PriceClass_100" 
    acm_certificate_arn = null 
    ssl_support_method  = "sni-only" 
 
    geo_restriction_type      = "none" 
    geo_restriction_locations = [] 
    
    origins = {
      S3Origin = {
        s3_bucket_key          = "static-content-bucket" 
        type                   = "S3" 
        origin_access_identity = "" 
      }
    }
    
    default_cache_behavior = { 
      target_origin_id       = "S3Origin" 
      viewer_protocol_policy = "redirect-to-https" 
      allowed_methods        = ["GET", "HEAD", "OPTIONS"] 
      cached_methods         = ["GET", "HEAD"] 
      
      forwarded_values = {
        query_string = false 
        cookies = {
      
          forward = "none" 
        }
      }
      
      min_ttl     = 0 
      default_ttl = 3600 
      max_ttl     = 86400 
    }
    
    ordered_cache_behaviors = [] 
    
    custom_error_responses = [
      {
        error_code            = 403 
        response_page_path    = "/index.html" 
        response_code         = 200 
        error_caching_min_ttl = 10 
      },
      {
        error_code            = 404 
        response_page_path    = "/index.html" 
    
        response_code         = 200 
        error_caching_min_ttl = 10 
      }
    ]
  }
}

# -----------------------------------------------------------------------------
# 11. LAMBDA FUNCTION CONFIGURATIONS
# -----------------------------------------------------------------------------
lambda_layers = {
  CommonLibs3Layer = {
    filename              = "../../layer_zips/common_libs.zip" 
    description           = "arm64 updates" 
    compatible_runtimes   = ["nodejs20.x"] 
    compatible_architectures = ["arm64", "x86_64"] 
 
  },
  CustomCapLibs3Layer = {
    filename              = "../../layer_zips/custom_cap_libs.zip" 
    description           = "arm64 updates" 
    compatible_runtimes   = ["nodejs20.x"] 
    compatible_architectures = ["arm64", "x86_64"] 
  },
  FileLambdaDependencies3Layer = {
    filename              = "../../layer_zips/file_deps.zip" 
    description           = "Dependencies for File Lambda" 
    compatible_runtimes   = ["nodejs20.x"] 
    compatible_architectures = ["arm64", "x86_64"] 
  },
  MongoDBManager3Layer = {
    filename              = "../../layer_zips/mongodb_manager.zip" 
    description           = "arm64 update" 
    compatible_runtimes   = ["nodejs20.x"] 
    compatible_architectures = ["x86_64", "arm64"] 
  },
  Frontmlib3Layer = {
    filename              = "../../layer_zips/frontmlib.zip" 
    description           = "arm64 updates" 
    compatible_runtimes   = ["nodejs20.x"] 
    compatible_architectures = ["x86_64", "arm64"] 
  }
}

lambda_functions = {
  DynamoTriggerForChannelsToES = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 3 
    memory_size     = 128 
    s3_bucket       = "frontm-lambda-code-store-1234" # Referenced variable for S3 bucket output 
    s3_key          = "DynamoTriggerForChannelsToES.zip" 
    tags            = { Name = "DynamoTriggerForChannelsToES" } 
    layers          = [
      "CommonLibs3Layer", 
      "Frontmlib3Layer" 
    ]
    environment_vars = {} 
  },
  DynamoTriggerForDomains = {
 
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 3 
    memory_size     = 128 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "DynamoTriggerForDomains.zip" 
    tags            = { Name = "DynamoTriggerForDomains" } 
    environment_vars = {} 
  },
  DynamoTriggerForRedis = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 3 
    memory_size     = 128 
    s3_bucket       = "frontm-lambda-code-store-1234" 
 
    s3_key          = "DynamoTriggerForRedis.zip" 
    tags            = { Name = "DynamoTriggerForRedis" } 
    environment_vars = {} 
  },
  DynamoTriggerForQueueUpdates = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 3 
    memory_size     = 128 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "DynamoTriggerForQueueUpdates.zip" 
    tags            = { Name = "DynamoTriggerForQueueUpdates" } 
    environment_vars = {} 
  },

  # General Lambdas (Lambda_Execution_Role)
  SubscribedBots = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "SubscribedBots.zip" 
    tags            = { Name = "SubscribedBots" } 
    environment_vars = {} 
  },
  FileLambda = { 
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "FileLambda.zip" 
    tags            = { Name = "FileLambda" } 
    environment_vars = {} 
  },
  PushNotificationHandler = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "PushNotificationHandler.zip" 
    tags            = { Name = "PushNotificationHandler" } 
    environment_vars = {} 
  },
  CapabilityExecutorLambda = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 900 
    memory_size     = 3008 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "CapabilityExecutorLambda.zip" 
    tags            = { Name = "CapabilityExecutorLambda" } 
    environment_vars = {
      LOGS_QUEUE        = "fm_ai_logging.fifo" 
      CUSTOM_CAP_BUCKET = "lambda-env-bucket" 
    }
  },
  AgentGuard = {
 
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 30 
    memory_size     = 128 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "AgentGuard.zip" 
    tags            = { Name = "AgentGuard" } 
    environment_vars = {} 
  },
  AnonymousDomainVerification = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 30 
    memory_size     = 128 
    s3_bucket       = "frontm-lambda-code-store-1234" 
 
    s3_key          = "AnonymousDomainVerification.zip" 
    tags            = { Name = "AnonymousDomainVerification" } 
    environment_vars = {} 
  },
  openAI = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "openAI.zip" 
    tags            = { Name = "openAI" } 
    environment_vars = {} 
  },
  BroadcastQueueReader = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
   
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "BroadcastQueueReader.zip" 
    tags            = { Name = "BroadcastQueueReader" } 
    environment_vars = {} 
  },
  elastiSearch = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "elastiSearch.zip" 
    tags            = { Name = "elastiSearch" } 
    environment_vars = {
      ELASTIC_SECRET = "ELASTIC" 
    }
  },
  presignedFileUrlGenerator = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "presignedFileUrlGenerator.zip" 
    tags            = { Name = "presignedFileUrlGenerator" } 
    environment_vars = {
      S3_BUCKET_NAME = "content-delivery-bucket" 
    }
  },
  catalogueLambda = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "catalogueLambda.zip" 
    tags            = { Name = "catalogueLambda" } 
    environment_vars = {} 
  },
  SendSQSMessages = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "SendSQSMessages.zip" 
    tags            = { Name = "SendSQSMessages" } 
    environment_vars = {
      SQS_QUEUE_NAME = "BOT_TO_BOT_POLLING_QUEUE" 
    }
  },
  TwilioMakeCallLambda = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "TwilioMakeCallLambda.zip" 
    tags            = { Name = "TwilioMakeCallLambda" } 
    environment_vars = {} 
  },
  AuthErrorsConfigLambda = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "AuthErrorsConfigLambda.zip" 
    tags            = { Name = "AuthErrorsConfigLambda" } 
    environment_vars = {} 
  },
  EmailModuleLambda = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 123 
    memory_size     = 128 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "EmailModuleLambda.zip" 
    tags            = { Name = "EmailModuleLambda" } 
    environment_vars = {} 
  },
  CrossDomainControlLambda = {
 
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "CrossDomainControlLambda.zip" 
    tags            = { Name = "CrossDomainControlLambda" } 
    environment_vars = {} 
  },
  RedisReadQueue = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
 
    s3_key          = "RedisReadQueue.zip" 
    tags            = { Name = "RedisReadQueue" } 
    environment_vars = {} 
  },
  redisPublish = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "redisPublish.zip" 
    tags            = { Name = "redisPublish" } 
    environment_vars = {} 
  },
  TwilioCallStatus = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
   
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "TwilioCallStatus.zip" 
    tags            = { Name = "TwilioCallStatus" } 
    environment_vars = {} 
  },
  logger = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 30 
    memory_size     = 128 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "logger.zip" 
    tags            = { Name = "logger" } 
    environment_vars = {
      LOG_QUEUE = "fm_ai_logging.fifo" 
    }
  },
  RedisWriteQueue = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "RedisWriteQueue.zip" 
    tags            = { Name = "RedisWriteQueue" } 
    environment_vars = {} 
  },
  favouriteConversations = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "favouriteConversations.zip" 
    tags            = { Name = "favouriteConversations" } 
    environment_vars = {} 
  },
  SQSLogger = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 30 
    memory_size     = 128 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "SQSLogger.zip" 
    tags            = { Name = "SQSLogger" } 
    environment_vars = {
   
      LOG_QUEUE = "fm_ai_logging.fifo" 
    }
  },
  timeLine = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "timeLine.zip" 
    tags            = { Name = "timeLine" } 
    environment_vars = {} 
  },
  SyncContacts = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "SyncContacts.zip" 
    tags            = { Name = "SyncContacts" } 
    environment_vars = {} 
  },
  PdfGenerator = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "PdfGenerator.zip" 
    tags            = { Name = "PdfGenerator" } 
    environment_vars = {} 
  },
  SQSBusinessDataHandlerLambda = {
    role_name       = "FrontMLambdaWithInvoke" 
 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "SQSBusinessDataHandlerLambda.zip" 
    tags            = { Name = "SQSBusinessDataHandlerLambda" } 
 
    environment_vars = { 
      BUSINESS_QUEUE = "fm_ai_business_data.fifo" 
    }
  },
  ResetConversationLambda = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
 
    s3_key          = "ResetConversationLambda.zip" 
    tags            = { Name = "ResetConversationLambda" } 
    environment_vars = {} 
  },
  ReadQueue = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "ReadQueue.zip" 
    tags            = { Name = "ReadQueue" } 
    environment_vars = {} 
  },
  ArchAndSendLambda = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
   
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "ArchAndSendLambda.zip" 
    tags            = { Name = "ArchAndSendLambda" } 
    environment_vars = {} 
  },
  frontm_postie_photoai = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "frontm_postie_photoai.zip" 
    tags            = { Name = "frontm_postie_photoai" } 
    environment_vars = {} 
  },
  videoConverterLambda = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 900 
    memory_size     = 3008 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "videoConverterLambda.zip" 
    tags            = { Name = "videoConverterLambda" } 
    environment_vars = {} 
  },
  MagicLinkLambda = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
   
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "MagicLinkLambda.zip" 
    tags            = { Name = "MagicLinkLambda" } 
    environment_vars = {} 
  },
  MongoDBChartsLambda = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "MongoDBChartsLambda.zip" 
    tags            = { Name = "MongoDBChartsLambda" } 
    environment_vars = {} 
  },
  aiAgentHandler = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "aiAgentHandler.zip" 
    tags            = { Name = "aiAgentHandler" } 
    environment_vars = {} 
  },
  DeleteUserLambda = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "DeleteUserLambda.zip" 
    tags            = { Name = "DeleteUserLambda" } 
    environment_vars = {} 
  },
  CreateUserLambda = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "CreateUserLambda.zip" 
    tags            = { Name = "CreateUserLambda" } 
    environment_vars = {} 
  },
  TwilioGetUserNameLambda = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "TwilioGetUserNameLambda.zip" 
    tags            = { Name = "TwilioGetUserNameLambda" } 
    environment_vars = {} 
  },
  MongoDBManager = {
    role_name       = "FrontMLambdaWithInvoke" 
 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 120 
    memory_size     = 2048 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "MongoDBManager.zip" 
    tags            = { Name = "MongoDBManager" } 
 
    environment_vars = { 
      MASTER_KEY       = "DefaultKMSKey" 
      MONGO_URI_SECRET = "MONGODB_URI" 
    }
  },
  AuthCredentialsHandler = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "AuthCredentialsHandler.zip" 
    tags            = { Name = "AuthCredentialsHandler" } 
    environment_vars = {} 
  },
  geoJSONValidationLambda = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "geoJSONValidationLambda.zip" 
    tags            = { Name = "geoJSONValidationLambda" } 
    environment_vars = {} 
  },
  ArchivedMessagesReader = {
    role_name       = "FrontMLambdaWithInvoke" 
   
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "ArchivedMessagesReader.zip" 
    tags            = { Name = "ArchivedMessagesReader" } 
   
    environment_vars = {} 
  },
  FrontmjsApiLambda = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "FrontmjsApiLambda.zip" 
    tags            = { Name = "FrontmjsApiLambda" } 
    environment_vars = {} 
  },
  AnonymousDomainDataHandler = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
   
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "AnonymousDomainDataHandler.zip" 
    tags            = { Name = "AnonymousDomainDataHandler" } 
    environment_vars = {} 
  },
  SQSActivityLambda = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
   
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "SQSActivityLambda.zip" 
    tags            = { Name = "SQSActivityLambda" } 
    environment_vars = {
      ACTIVITY_QUEUE = "fm_js_activity.fifo" 
    }
  },
  RunScheduledJobLambda = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "RunScheduledJobLambda.zip" 
    tags            = { Name = "RunScheduledJobLambda" } 
    environment_vars = {} 
  },
  BotPublisher = {
    role_name       = "FrontMLambdaWithInvoke" 
    handler         = "index.handler" 
    runtime         = "nodejs20.x" 
    timeout         = 300 
    memory_size     = 1024 
    s3_bucket       = "frontm-lambda-code-store-1234" 
    s3_key          = "BotPublisher.zip" 
    tags            = { Name = "BotPublisher" } 
    environment_vars = {} 
  },
}

# -----------------------------------------------------------------------------
# 12. API GATEWAY REST API CONFIGURATIONS
# -----------------------------------------------------------------------------
api_gateways = {
  presignedFileUrlGenerator-API = {
    description   = "Generates presigned URLs"
    stage_name    = "dev"
    endpoint_type = "REGIONAL"
    tags          = { Name = "presignedFileUrlGenerator-API" }
    resources = {
      "proxy" = {
        path_part = "{proxy+}"
        methods = {
          "ANY" = {
            authorization = "NONE"
            integration = {
              type                    = "AWS_PROXY"
              integration_http_method = "POST"
              lambda_function_name    = "presignedFileUrlGenerator"
            }
          }
        }
      }
    }
  },
  
  FrontmjsApi = {
    description   = "FrontM JS API Gateway"
    stage_name    = "item"
    endpoint_type = "EDGE"
    tags          = { Name = "FrontmjsApi" }
    resources = {
      "proxy" = {
        path_part = "{proxy+}"
        methods = {
          "ANY" = {
            authorization = "NONE"
            integration = {
              type                    = "AWS_PROXY"
              integration_http_method = "POST"
              lambda_function_name    = "FrontmjsApiLambda"
            }
          }
        }
      }
    }
  },
  
  File = {
    description   = "File Upload/Download API"
    stage_name    = "dev"
    endpoint_type = "REGIONAL"
    tags          = { Name = "FileAPI" }
    resources = {
      "files" = {
        path_part = "files"
        methods = {
          "ANY" = {
            authorization = "AWS_IAM"
            integration = {
              type                    = "AWS_PROXY"
              integration_http_method = "POST"
              lambda_function_name    = "FileLambda"  
            }
          }
        }
      }
    }
  },
  
  anonymousDomainVerification = {
    description   = "Anonymous Domain Verification"
    stage_name    = "stage"
    endpoint_type = "REGIONAL"
    tags          = { Name = "AnonDomainVerifAPI" }
    resources = {
      "verify" = {
        path_part = "verify"
        methods = {
          "POST" = {
            authorization = "NONE"
            integration = {
              type                    = "AWS_PROXY"
              integration_http_method = "POST"
              lambda_function_name    = "AnonymousDomainVerification"
            }
          }
        }
      }
    }
  }
}

elasticache_clusters = {
  SessionCache = {
    description          = "Session cache cluster"
    node_type            = "cache.t3.small", 
    num_cache_clusters   = 3, 
    parameter_group_name = "default.redis6.x", 
    tags                 = { Name = "Session-Redis" } 
  }
}