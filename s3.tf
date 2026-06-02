resource "aws_s3_bucket" "cheat_sheet" {
  bucket = var.bucket_name

  tags = merge(local.common_tags, {
    Name = var.bucket_name
  })
}

resource "aws_s3_bucket_public_access_block" "cheat_sheet" {
  bucket = aws_s3_bucket.cheat_sheet.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "cheat_sheet" {
  bucket = aws_s3_bucket.cheat_sheet.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_object" "cheat_sheet" {
  bucket       = aws_s3_bucket.cheat_sheet.id
  key          = "index.html"
  source       = local.cheat_sheet_path
  content_type = "text/html"
  etag         = local.cheat_sheet_etag

  tags = local.common_tags
}
