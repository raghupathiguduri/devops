######################
# S3 Bucket Resources
######################
resource "aws_s3_bucket" "bucket" {
  for_each = var.s3_buckets

  bucket = each.value.bucket_name
  tags = merge(
    var.default_tags,
    each.value.tags
  )
}

# Public access block
resource "aws_s3_bucket_public_access_block" "bucket" {
  for_each = aws_s3_bucket.bucket

  bucket                    = each.value.id
  # Block public access if is_public is false (standard best practice)
  block_public_acls       = lookup(each.value, "is_public", false) ? false : true
  block_public_policy     = lookup(each.value, "is_public", false) ? false : true
  ignore_public_acls      = lookup(each.value, "is_public", false) ? false : true
  restrict_public_buckets = lookup(each.value, "is_public", false) ? false : true
}

# Public bucket policy (only applied if is_public = true)
resource "aws_s3_bucket_policy" "bucket" {
  for_each = { for k, v in aws_s3_bucket.bucket : k => v if var.s3_buckets[k].is_public }

  bucket = each.value.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicListBucket"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:ListBucket"
        Resource  = each.value.arn
      },
      {
        Sid       = "PublicReadObjects"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${each.value.arn}/*"
      }
    ]
  })
}

# CORS configuration (applied to all buckets)
resource "aws_s3_bucket_cors_configuration" "bucket" {
  for_each = aws_s3_bucket.bucket

  bucket = each.value.id

  cors_rule {
    allowed_headers = ["*"]
    allowed_methods = ["HEAD", "GET", "POST", "PUT"]
    allowed_origins = ["*"]
    expose_headers  = ["ETag"]
  }
}
