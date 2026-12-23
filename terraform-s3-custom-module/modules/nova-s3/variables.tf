# ── nova-s3 custom module — input variables ───────────────────────────────────

variable "bucket_name" {
  description = "Globally unique S3 bucket name"
  type        = string
}

variable "environment" {
  description = "Deployment environment (dev | staging | prod)"
  type        = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

# ── Feature flags ─────────────────────────────────────────────────────────────

variable "enable_versioning" {
  description = "Enable S3 object versioning"
  type        = bool
  default     = false
}

variable "enable_encryption" {
  description = "Enable server-side encryption (AES-256)"
  type        = bool
  default     = false
}

variable "force_destroy" {
  description = "Delete all objects when the bucket is destroyed"
  type        = bool
  default     = false
}

variable "enable_logging" {
  description = "Enable S3 server access logging"
  type        = bool
  default     = false
}

variable "logging_target_bucket" {
  description = "Name of the bucket that receives access logs (required when enable_logging = true)"
  type        = string
  default     = ""
}

variable "logging_target_prefix" {
  description = "Key prefix for access log objects"
  type        = string
  default     = "access-logs/"
}

# ── Lifecycle ─────────────────────────────────────────────────────────────────

variable "lifecycle_expiry_days" {
  description = "Days after which non-current objects expire (0 = no rule)"
  type        = number
  default     = 0
}

# ── Tags ──────────────────────────────────────────────────────────────────────

variable "tags" {
  description = "Additional tags to merge onto the bucket"
  type        = map(string)
  default     = {}
}
