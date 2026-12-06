variable "bucket_name" {
  description = "Name of the S3 bucket."
  type        = string
}

variable "force_destroy" {
  description = "Allow destroying the bucket even when objects exist."
  type        = bool
  default     = true
}

variable "versioning_enabled" {
  description = "Enable S3 bucket versioning."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags applied to storage resources."
  type        = map(string)
  default     = {}
}
