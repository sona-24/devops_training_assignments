# ── nova-s3 module outputs ────────────────────────────────────────────────────

output "bucket_id" {
  description = "Name / ID of the S3 bucket"
  value       = module.s3_bucket.s3_bucket_id
}

output "bucket_arn" {
  description = "ARN of the S3 bucket"
  value       = module.s3_bucket.s3_bucket_arn
}

output "bucket_domain_name" {
  description = "Bucket domain name"
  value       = module.s3_bucket.s3_bucket_bucket_domain_name
}

output "bucket_regional_domain_name" {
  description = "Regional bucket domain name"
  value       = module.s3_bucket.s3_bucket_bucket_regional_domain_name
}

output "bucket_region" {
  description = "AWS region where the bucket lives"
  value       = module.s3_bucket.s3_bucket_region
}
