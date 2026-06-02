output "cheat_sheet_url" {
  description = "HTTPS URL to open in your browser and link from your portfolio."
  value       = "https://${aws_cloudfront_distribution.cheat_sheet.domain_name}"
}

output "s3_bucket_name" {
  description = "Name of the private S3 bucket storing index.html."
  value       = aws_s3_bucket.cheat_sheet.id
}

output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID (useful for debugging and manual invalidations)."
  value       = aws_cloudfront_distribution.cheat_sheet.id
}
