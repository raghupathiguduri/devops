variable "s3_buckets" {
  description = "Map of S3 bucket configurations."
  type = map(object({ 
    bucket_name = string, 
    is_public   = bool, 
    tags        = map(string) 
  }))
}

variable "default_tags" {
  description = "Common tags to apply to all S3 resources."
  type        = map(string)
}
