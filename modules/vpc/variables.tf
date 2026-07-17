# ---------------------------------------------------------------------------
# REQUIRED PARAMETERS
# ---------------------------------------------------------------------------

variable "name_prefix" {
  description = "Prefix used for naming all resources"
  type        = string
}

variable "cidr_block" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets"
  type        = list(string)
}

variable "availability_zones" {
  description = "Availability zones for subnets"
  type        = list(string)
}

# ---------------------------------------------------------------------------
# OPTIONAL PARAMETERS
# ---------------------------------------------------------------------------

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}

  validation {
    condition     = alltrue([for k in ["Project", "Environment", "ManagedBy"] : contains(keys(var.tags), k)])
    error_message = "Missing required tag(s). Each component must set: Project, Environment, ManagedBy."
  }
}
