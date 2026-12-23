# ══════════════════════════════════════════════════════════════════════════════
# Nova S3 — Three environment buckets using the nova-s3 custom module
#
# Comparison table:
# ┌──────────────────────┬──────────┬───────────┬──────────┐
# │ Feature              │ dev      │ staging   │ prod     │
# ├──────────────────────┼──────────┼───────────┼──────────┤
# │ Versioning           │ OFF      │ ON        │ ON       │
# │ Encryption (AES-256) │ OFF      │ ON        │ ON       │
# │ Lifecycle expiry     │ 30 days  │ 90 days   │ 365 days │
# │ Force destroy        │ true     │ true      │ false    │
# │ Access logging       │ OFF      │ OFF       │ ON       │
# └──────────────────────┴──────────┴───────────┴──────────┘
# ══════════════════════════════════════════════════════════════════════════════

# ── Prod log bucket (created before prod bucket so it can receive logs) ───────
# This is a plain S3 bucket — not managed by the custom module — to avoid
# a circular dependency (a bucket cannot log to itself).
resource "aws_s3_bucket" "prod_logs" {
  bucket        = "${var.bucket_prefix}-prod-logs"
  force_destroy = false

  tags = {
    Name        = "${var.bucket_prefix}-prod-logs"
    Environment = "prod"
    Purpose     = "access-logs"
    ManagedBy   = "terraform"
  }
}

resource "aws_s3_bucket_public_access_block" "prod_logs" {
  bucket                  = aws_s3_bucket.prod_logs.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Allow the prod bucket (via S3 log delivery) to write into the log bucket
resource "aws_s3_bucket_policy" "prod_logs" {
  bucket = aws_s3_bucket.prod_logs.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "AllowS3LogDelivery"
      Effect = "Allow"
      Principal = {
        Service = "logging.s3.amazonaws.com"
      }
      Action   = "s3:PutObject"
      Resource = "${aws_s3_bucket.prod_logs.arn}/*"
      Condition = {
        StringEquals = {
          "aws:SourceAccount" = data.aws_caller_identity.current.account_id
        }
      }
    }]
  })
}

data "aws_caller_identity" "current" {}

# ══════════════════════════════════════════════════════════════════════════════
# DEV bucket
# ── no versioning, no encryption, short 30-day lifecycle, easy to destroy ──
# ══════════════════════════════════════════════════════════════════════════════
module "s3_dev" {
  source = "./modules/nova-s3"

  bucket_name = "${var.bucket_prefix}-dev"
  environment = "dev"

  enable_versioning = false # dev doesn't need history
  enable_encryption = false # plain storage for quick testing
  force_destroy     = true  # wipe bucket when tearing down dev env
  enable_logging    = false # no access logging in dev

  lifecycle_expiry_days = 30 # clean up non-current versions after 30 days

  tags = {
    CostCentre = "engineering-dev"
    Team       = "nova"
  }
}

# ══════════════════════════════════════════════════════════════════════════════
# STAGING bucket
# ── versioning ON, encryption ON, 90-day lifecycle, still destroyable ────────
# ══════════════════════════════════════════════════════════════════════════════
module "s3_staging" {
  source = "./modules/nova-s3"

  bucket_name = "${var.bucket_prefix}-staging"
  environment = "staging"

  enable_versioning = true  # mirrors prod — catch versioning issues early
  enable_encryption = true  # AES-256 at rest
  force_destroy     = true  # still safe to destroy staging
  enable_logging    = false # no access logging in staging

  lifecycle_expiry_days = 90 # keep non-current versions 3 months

  tags = {
    CostCentre = "engineering-staging"
    Team       = "nova"
  }
}

# ══════════════════════════════════════════════════════════════════════════════
# PROD bucket
# ── versioning ON, encryption ON, 365-day lifecycle, logging ON, no-destroy ──
# ══════════════════════════════════════════════════════════════════════════════
module "s3_prod" {
  source = "./modules/nova-s3"

  bucket_name = "${var.bucket_prefix}-prod"
  environment = "prod"

  enable_versioning = true  # full version history in production
  enable_encryption = true  # AES-256 at rest
  force_destroy     = false # protect prod data — destroy will fail if bucket has objects

  enable_logging        = true                       # track every request in prod
  logging_target_bucket = aws_s3_bucket.prod_logs.id # separate log bucket
  logging_target_prefix = "access-logs/"

  lifecycle_expiry_days = 365 # keep non-current versions for 1 year

  tags = {
    CostCentre      = "engineering-prod"
    Team            = "nova"
    DataClass       = "sensitive"
    ComplianceScope = "yes"
  }
}
