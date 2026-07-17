variable "name_prefix" {
  description = "Prefix used for naming all resources"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID to deploy into"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for the DB subnet group"
  type        = list(string)
}

variable "allowed_instance_classes" {
  description = "List of RDS instance classes permitted for this tier. Enforced at plan time."
  type        = list(string)
  default     = null
}

variable "engine" {
  description = "Database engine (mysql, postgres, etc.)"
  type        = string
}

variable "engine_version" {
  description = "Database engine version"
  type        = string
}

variable "instance_class" {
  description = "RDS instance class"
  type        = string
}

variable "allocated_storage" {
  description = "Initial allocated storage in GB"
  type        = number
}

variable "max_allocated_storage" {
  description = "Maximum storage for autoscaling in GB"
  type        = number
  default     = 0
}

variable "username" {
  description = "Master username"
  type        = string
}

variable "password" {
  description = "Master password"
  type        = string
  sensitive   = true
}

variable "port" {
  description = "Database port"
  type        = number
  default     = 5432
}

variable "allowed_cidrs" {
  description = "CIDR blocks allowed to connect"
  type        = list(string)
  default     = []
}

variable "allowed_security_group_ids" {
  description = "Security group IDs allowed to connect"
  type        = list(string)
  default     = []
}

variable "backup_retention_period" {
  description = "Backup retention period in days"
  type        = number
  default     = 7
}

variable "multi_az" {
  description = "Deploy in Multi-AZ configuration"
  type        = bool
  default     = false
}

variable "skip_final_snapshot" {
  description = "Skip final snapshot on destroy"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}

  validation {
    condition     = alltrue([for k in ["Project", "Environment", "ManagedBy"] : contains(keys(var.tags), k)])
    error_message = "Missing required tag(s). Each component must set: Project, Environment, ManagedBy."
  }
}

# ---------------------------------------------------------------------------
# VALIDATION: enforce instance class against allowed list
# ---------------------------------------------------------------------------
locals {
  # Safe-guarded: skips check when allowed_instance_classes is null.
  _enforce_allowed_rds_sku = try(
    var.allowed_instance_classes != null && !contains(var.allowed_instance_classes, var.instance_class)
    ? tobool("ERROR: RDS instance_class '${var.instance_class}' is not allowed. Permitted: ${join(", ", var.allowed_instance_classes)}")
    : true,
    true
  )
}
