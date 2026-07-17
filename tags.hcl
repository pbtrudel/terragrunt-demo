# =============================================================================
# TAG STANDARDS — consumed by root.hcl and all environment configs.
# Include via: read_terragrunt_config(find_in_parent_folders("tags.hcl"))
# =============================================================================

locals {
  # Canonical tag keys. Keep these in sync with standards.hcl tag_keys.
  tag_keys = {
    project     = "Project"
    environment = "Environment"
    component   = "Component"
    managed_by  = "ManagedBy"
    role        = "Role"
    cost_center = "CostCenter"
  }

  # Value applied to the ManagedBy tag on every resource.
  managed_by_value = "terragrunt"

  # Tags every component MUST set. root.hcl validates these at plan time.
  required_tags = [
    "Project",
    "Environment",
    "ManagedBy",
  ]
}
