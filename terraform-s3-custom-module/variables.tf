variable "aws_region" {
  description = "AWS region for all buckets"
  type        = string
  default     = "ap-south-1"
}

variable "bucket_prefix" {
  description = <<-EOT
    Globally unique prefix for bucket names.
    Final name = <prefix>-<env>  e.g. nova-acme-dev
    Change this to something unique — S3 bucket names are global across all AWS accounts.
  EOT
  type        = string
  default     = "nova-acme"
}
