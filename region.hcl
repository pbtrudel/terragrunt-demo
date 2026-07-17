# =============================================================================
# REGION CONFIG — consumed by root.hcl to set the AWS provider region.
# Include via: read_terragrunt_config(find_in_parent_folders("region.hcl"))
# =============================================================================

locals {
  region = "us-east-1"
}
