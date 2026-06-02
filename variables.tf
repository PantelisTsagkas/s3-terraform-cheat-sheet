variable "aws_region" {
  type        = string
  description = "AWS region for the S3 bucket (CloudFront is global)."
  default     = "eu-west-2"
}

variable "aws_profile" {
  type        = string
  description = "AWS CLI profile name for authentication."
}

variable "bucket_name" {
  type        = string
  description = "Globally unique S3 bucket name for the cheat sheet."

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$", var.bucket_name))
    error_message = "Bucket name must be 3–63 characters, lowercase letters, numbers, dots, and hyphens only."
  }
}

variable "cheat_sheet_source" {
  type        = string
  description = "Path to the HTML file uploaded as index.html in S3."
  default     = "terraform_cheat_sheet.html"
}

variable "project_tag" {
  type        = string
  description = "Value for the Project tag on created resources."
  default     = "terraform-cheat-sheet"
}
