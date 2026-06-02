resource "aws_cloudfront_origin_access_control" "cheat_sheet" {
  name                              = "${var.bucket_name}-oac"
  description                       = "OAC for ${var.bucket_name} cheat sheet"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "cheat_sheet" {
  enabled             = true
  is_ipv6_enabled     = true
  comment             = "Terraform cheat sheet static site"
  default_root_object = "index.html"
  price_class         = "PriceClass_100"

  origin {
    domain_name              = aws_s3_bucket.cheat_sheet.bucket_regional_domain_name
    origin_id                = "S3-${aws_s3_bucket.cheat_sheet.id}"
    origin_access_control_id = aws_cloudfront_origin_access_control.cheat_sheet.id
  }

  default_cache_behavior {
    allowed_methods        = ["GET", "HEAD", "OPTIONS"]
    cached_methods         = ["GET", "HEAD"]
    target_origin_id       = "S3-${aws_s3_bucket.cheat_sheet.id}"
    viewer_protocol_policy = "redirect-to-https"
    compress               = true

    forwarded_values {
      query_string = false

      cookies {
        forward = "none"
      }
    }

    min_ttl     = 0
    default_ttl = 3600
    max_ttl     = 86400
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  tags = local.common_tags

  depends_on = [aws_s3_object.cheat_sheet]
}

data "aws_iam_policy_document" "cheat_sheet_cloudfront" {
  statement {
    sid    = "AllowCloudFrontServicePrincipal"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.cheat_sheet.arn}/*"]

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.cheat_sheet.arn]
    }
  }
}

resource "aws_s3_bucket_policy" "cheat_sheet" {
  bucket = aws_s3_bucket.cheat_sheet.id
  policy = data.aws_iam_policy_document.cheat_sheet_cloudfront.json

  depends_on = [
    aws_s3_bucket_public_access_block.cheat_sheet,
    aws_cloudfront_distribution.cheat_sheet,
  ]
}
