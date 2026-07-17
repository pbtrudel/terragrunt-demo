variable "name_prefix" {
  description = "Prefix used for naming the bucket"
  type        = string
}

variable "bucket_name" {
  description = "Logical bucket name (prefix + name + account appended)"
  type        = string
}

variable "enable_versioning" {
  description = "Enable S3 bucket versioning"
  type        = bool
  default     = false
}

variable "block_public_access" {
  description = "Block all public access to the bucket"
  type        = bool
  default     = true
}

variable "kms_key_id" {
  description = "KMS key ID for encryption (null = SSE-S3)"
  type        = string
  default     = null
}

variable "tags" {
  description = "Common tags applied to the bucket"
  type        = map(string)
  default     = {}

  validation {
    condition     = alltrue([for k in ["Project", "Environment", "ManagedBy"] : contains(keys(var.tags), k)])
    error_message = "Missing required tag(s). Each component must set: Project, Environment, ManagedBy."
  }
}
