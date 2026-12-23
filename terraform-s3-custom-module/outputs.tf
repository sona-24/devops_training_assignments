# ── DEV ───────────────────────────────────────────────────────────────────────
output "dev_bucket_id" {
  description = "dev bucket name"
  value       = module.s3_dev.bucket_id
}

output "dev_bucket_arn" {
  description = "dev bucket ARN"
  value       = module.s3_dev.bucket_arn
}

# ── STAGING ───────────────────────────────────────────────────────────────────
output "staging_bucket_id" {
  description = "staging bucket name"
  value       = module.s3_staging.bucket_id
}

output "staging_bucket_arn" {
  description = "staging bucket ARN"
  value       = module.s3_staging.bucket_arn
}

# ── PROD ──────────────────────────────────────────────────────────────────────
output "prod_bucket_id" {
  description = "prod bucket name"
  value       = module.s3_prod.bucket_id
}

output "prod_bucket_arn" {
  description = "prod bucket ARN"
  value       = module.s3_prod.bucket_arn
}

output "prod_log_bucket_id" {
  description = "prod access-log bucket name"
  value       = aws_s3_bucket.prod_logs.id
}

# ── Summary table ─────────────────────────────────────────────────────────────
output "bucket_summary" {
  description = "All bucket names grouped by environment"
  value = {
    dev     = module.s3_dev.bucket_id
    staging = module.s3_staging.bucket_id
    prod    = module.s3_prod.bucket_id
    logs    = aws_s3_bucket.prod_logs.id
  }
}
