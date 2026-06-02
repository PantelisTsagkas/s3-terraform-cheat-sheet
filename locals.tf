locals {
  cheat_sheet_path = "${path.module}/${var.cheat_sheet_source}"
  cheat_sheet_etag = filemd5(local.cheat_sheet_path)
  common_tags = {
    Project   = var.project_tag
    ManagedBy = "Terraform"
  }
}
