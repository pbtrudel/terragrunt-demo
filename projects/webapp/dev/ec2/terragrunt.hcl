# =============================================================================
# EC2 — dev
# =============================================================================

include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  # Read project-level config for project name and base tags.
  project   = read_terragrunt_config(find_in_parent_folders("terragrunt.hcl"))
  # Read central standards for naming, SKU allow-lists, role definitions, and env defaults.
  standards = read_terragrunt_config(find_in_parent_folders("standards.hcl"))

  env_tier = "dev"
  component = "ec2"

  # e.g. webapp-dev-ec2
  name_prefix = format(
    local.standards.locals.naming.pattern,
    local.project.locals.project_name,
    local.env_tier,
    local.component,
  )

  # Tier-specific defaults from standards (backup retention, sizing hints, etc.).
  env_defaults = local.standards.locals.env_defaults[local.env_tier]

  # Restrict instance types to the dev allow-list from standards.
  allowed_skus = local.standards.locals.ec2_allowed_skus[local.env_tier]

  # Look up the "web" role definition — determines ingress ports and SSH policy.
  role = local.standards.locals.roles.web
}

# EC2 runs in the VPC created by the sibling vpc component. Read its outputs.
dependency "vpc" {
  config_path = "../vpc"
}

terraform {
  source = "../../../../modules//ec2"
}

inputs = {
  name_prefix = local.name_prefix

  # Network wiring from the VPC dependency.
  vpc_id     = dependency.vpc.outputs.vpc_id
  subnet_ids = dependency.vpc.outputs.public_subnet_ids

  # Role + SKU compliance — the module will reject unapproved instance types
  # at plan time via its validation locals.
  vm_role                = "web"
  allowed_instance_types = local.allowed_skus

  # Dev: minimal footprint, smallest permitted type.
  instance_type    = "t3.micro"
  instance_count   = 1
  ami_id           = "ami-0c55b159cbfafe1f0"
  root_volume_size = 10

  # Build ingress rules from the role definition:
  #   - web ports (80, 443) open to 0.0.0.0/0
  #   - SSH (22) restricted to the VPC CIDR
  ingress_rules = concat(
    [
      for port in local.role.ingress_ports : {
        description = local.role.description
        from_port   = port
        to_port     = port
        protocol    = local.role.ingress_protocol
        cidr_blocks = local.role.ingress_cidrs
      }
    ],
    local.role.allow_ssh ? [
      {
        description = "SSH from VPC"
        from_port   = 22
        to_port     = 22
        protocol    = "tcp"
        cidr_blocks = ["10.10.0.0/16"]
      }
    ] : [],
  )

  tags = merge(local.project.locals.tags, {
    Environment = local.env_tier
  })
}
