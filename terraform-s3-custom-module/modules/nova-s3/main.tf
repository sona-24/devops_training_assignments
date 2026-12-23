# ── nova-s3 custom module ─────────────────────────────────────────────────────
# A thin opinionated wrapper around the official Terraform AWS S3 module.
# Source: https://registry.terraform.io/modules/terraform-aws-modules/s3-bucket/aws

module "s3_bucket" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "~> 4.0"

  # ── Identity ────────────────────────────────────────────────────────────────
  bucket        = var.bucket_name
  force_destroy = var.force_destroy

  # ── Versioning ───────────────────────────────────────────────────────────────
  versioning = {
    enabled    = var.enable_versioning
    mfa_delete = "Disabled"
  }

  # ── Server-side encryption ───────────────────────────────────────────────────
  # Only applied when enable_encryption = true
  server_side_encryption_configuration = var.enable_encryption ? {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  } : {}

  # ── Lifecycle rules ──────────────────────────────────────────────────────────
  # Expire non-current versions after lifecycle_expiry_days (skipped when 0)
  lifecycle_rule = var.lifecycle_expiry_days > 0 ? [
    {
      id      = "expire-noncurrent-versions"
      enabled = true

      noncurrent_version_expiration = {
        days = var.lifecycle_expiry_days
      }

      # Also clean up incomplete multipart uploads
      abort_incomplete_multipart_upload_days = 7
    }
  ] : []

  # ── Access logging ───────────────────────────────────────────────────────────
  logging = var.enable_logging && var.logging_target_bucket != "" ? {
    target_bucket = var.logging_target_bucket
    target_prefix = var.logging_target_prefix
  } : {}

  # ── Block all public access ───────────────────────────────────────────────────
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  # ── Tags ─────────────────────────────────────────────────────────────────────
  tags = merge(
    {
      Environment = var.environment
      ManagedBy   = "terraform"
      Module      = "nova-s3"
    },
    var.tags
  )
}
