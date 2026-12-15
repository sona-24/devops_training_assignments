
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "bucket_prefix" {
  description = "S3 bucket name prefix"
  type        = string
  default     = "terraform-demo-bucket"
}

variable "environment" {
  description = "Environment"
  type        = string
  default     = "dev"
}
