# Terraform cheat sheet — S3 + CloudFront hosting

Host [`terraform_cheat_sheet.html`](terraform_cheat_sheet.html) on AWS using Infrastructure as Code. The bucket stays **private**; visitors reach the file only through **CloudFront** (HTTPS).

![Terraform cheat sheet — live preview](assets/cheat-sheet-preview.png)

*Live cheat sheet served over HTTPS via CloudFront (dark theme, mobile-friendly).*

## Architecture

```
You (Terraform CLI)
    → creates/updates S3 bucket + index.html + CloudFront distribution
Portfolio visitor
    → https://dxxxx.cloudfront.net/  →  CloudFront  →  S3 (private, OAC only)
```

| Resource | Why it exists |
|----------|----------------|
| `aws_s3_bucket` | Stores `index.html` (uploaded from your local HTML file). |
| `aws_s3_bucket_public_access_block` | Ensures the bucket is not publicly listable/readable. |
| `aws_s3_object` | Uploads the cheat sheet; `etag` detects file changes on the next `apply`. |
| `aws_cloudfront_origin_access_control` | Lets CloudFront read S3 with SigV4; replaces old public-bucket patterns. |
| `aws_cloudfront_distribution` | Public HTTPS URL for your portfolio link. |
| `aws_s3_bucket_policy` | Allows **only** your distribution to `GetObject`. |
| (manual step) | After HTML changes, optionally run a CloudFront invalidation (see below). |

## Prerequisites

1. **Terraform** 1.11+ — `terraform version`
2. **AWS CLI** with a working profile — `aws sts get-caller-identity --profile <profile>`
3. A **globally unique** bucket name (S3 names are shared across all AWS customers).

## Quick start (learning path)

### 1. Configure variables

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars`:

```hcl
aws_region  = "eu-west-2"
aws_profile = "default"   # your CLI profile name
bucket_name = "pantelis-tf-cheatsheet-2026"  # must be unique worldwide
```

`terraform.tfvars` is gitignored so your bucket name stays local.

### 2. Initialise Terraform

```bash
terraform init
```

**What happened:** Terraform downloaded the AWS provider into `.terraform/` and created `.terraform.lock.hcl` so everyone uses the same provider version.

### 3. Validate and format

```bash
terraform fmt -recursive
terraform validate
```

### 4. Preview changes

```bash
terraform plan
```

**What to look for:** On first run you should see mostly **create** actions: bucket, object, CloudFront distribution, bucket policy, invalidation. No `destroy` unless you already had conflicting resources.

### 5. Apply

```bash
terraform apply
```

Type `yes` when prompted. **CloudFront can take 3–5 minutes** on first create — that is normal.

### 6. Get your public URL

```bash
terraform output cheat_sheet_url
```

Open that URL in a browser. You should see the cheat sheet. (Google Fonts load from the internet.)

### 7. Link from your portfolio

In your Terraform blog modal (other project), add something like:

```html
<a href="https://YOUR_CLOUDFRONT_DOMAIN" target="_blank" rel="noopener noreferrer">
  Open Terraform cheat sheet
</a>
```

Use the exact value from `terraform output cheat_sheet_url`.

### 8. Update the HTML later

1. Edit `terraform_cheat_sheet.html`
2. Run `terraform plan` — you should see `aws_s3_object.cheat_sheet` update (etag change)
3. Run `terraform apply`
4. If the site still shows old content, invalidate the CDN cache:

```bash
aws cloudfront create-invalidation \
  --distribution-id "$(terraform output -raw cloudfront_distribution_id)" \
  --paths "/*" \
  --profile "$(grep aws_profile terraform.tfvars | cut -d= -f2 | tr -d ' \"')"
```

5. Hard-refresh the browser

## Common issues

| Problem | What to do |
|---------|------------|
| `BucketAlreadyExists` | Pick another `bucket_name` in `terraform.tfvars`. |
| `Error: No valid credential sources` | Check `aws_profile` and run `aws sts get-caller-identity --profile …`. |
| `AccessDenied` on apply | Your IAM user/role needs S3 and CloudFront create permissions. |
| Old content after apply | Invalidation runs automatically; try a hard refresh or wait ~1 min. |
| 403 from CloudFront URL | Usually bucket policy/OAC mismatch — re-run `terraform apply` after distribution is **Deployed**. |

## Tear down (avoid charges)

```bash
terraform destroy
```

This removes the bucket, object, CloudFront distribution, and related resources. **Empty the bucket first** if destroy complains — Terraform normally deletes the object it manages.

## File map

| File | Role |
|------|------|
| `versions.tf` | Terraform and provider version constraints |
| `providers.tf` | AWS provider (region + profile) |
| `variables.tf` | Input variables |
| `locals.tf` | File path, etag, tags |
| `s3.tf` | Bucket, encryption, HTML upload |
| `cloudfront.tf` | OAC, distribution, bucket policy |
| `outputs.tf` | Public URL and IDs |
| `terraform.tfvars.example` | Template for your local `terraform.tfvars` |

## Next lessons (not in this repo yet)

- Remote state in S3 with `use_lockfile`
- Custom domain (Route 53 + ACM certificate on CloudFront)
- GitHub Actions to run `plan` / `apply` on push

## Cost

Typical portfolio traffic: within free tier or a few cents per month for S3 storage and CloudFront data transfer.
