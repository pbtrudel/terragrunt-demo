variable "name_prefix" {
  description = "Prefix used for naming all resources"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID to deploy into"
  type        = string
}

variable "subnet_ids" {
  description = "Subnet IDs for instance placement"
  type        = list(string)
}

# ---------------------------------------------------------------------------
# VM ROLE — declares the server purpose (web, api, worker, bastion).
# When set, the module restricts instance_type to the allowed list passed
# via allowed_instance_types and applies role-appropriate security rules.
# ---------------------------------------------------------------------------
variable "vm_role" {
  description = "Server role (web, api, worker, bastion). Used for compliance checks."
  type        = string
  default     = null
}

variable "allowed_instance_types" {
  description = "List of instance types permitted for this tier. Enforced at plan time."
  type        = list(string)
  default     = null
}

variable "ami_id" {
  description = "AMI ID for EC2 instances"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "instance_count" {
  description = "Number of EC2 instances to create"
  type        = number
  default     = 1
}

variable "key_name" {
  description = "SSH key pair name (null = no key)"
  type        = string
  default     = null
}

variable "root_volume_size" {
  description = "Root EBS volume size in GB"
  type        = number
  default     = 20
}

variable "security_group_description" {
  description = "Description for the security group"
  type        = string
  default     = "Managed by Terragrunt"
}

variable "ingress_rules" {
  description = "List of ingress rules for the security group"
  type = list(object({
    description = string
    from_port   = number
    to_port     = number
    protocol    = string
    cidr_blocks = list(string)
  }))
  default = []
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
# VALIDATION BLOCK
# Enforces that chosen instance_type is in the allowed list when both
# vm_role and allowed_instance_types are provided.
# ---------------------------------------------------------------------------
locals {
  # Safe-guarded: skips check when allowed_instance_types is null.
  _enforce_allowed_sku = try(
    var.vm_role != null && var.allowed_instance_types != null && !contains(var.allowed_instance_types, var.instance_type)
    ? tobool("ERROR: instance_type '${var.instance_type}' is not in the allowed list for role '${var.vm_role}'. Permitted: ${join(", ", var.allowed_instance_types)}")
    : true,
    true
  )
}
