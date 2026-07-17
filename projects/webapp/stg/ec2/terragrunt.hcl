# =============================================================================
# EC2 — stg
# =============================================================================

include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  project   = read_terragrunt_config(find_in_parent_folders("terragrunt.hcl"))
  standards = read_terragrunt_config(find_in_parent_folders("standards.hcl"))

  env_tier = "stg"
  component = "ec2"

  # e.g. webapp-stg-ec2
  name_prefix = format(
    local.standards.locals.naming.pattern,
    local.project.locals.project_name,
    local.env_tier,
    local.component,
  )

  env_defaults = local.standards.locals.env_defaults[local.env_tier]
  allowed_skus = local.standards.locals.ec2_allowed_skus[local.env_tier]
  role         = local.standards.locals.roles.web
}

dependency "vpc" {
  config_path = "../vpc"
}

terraform {
  source = "../../../../modules//ec2"
}

inputs = {
  name_prefix = local.name_prefix
  vpc_id      = dependency.vpc.outputs.vpc_id
  subnet_ids  = dependency.vpc.outputs.public_subnet_ids

  vm_role                = "web"
  allowed_instance_types = local.allowed_skus

  # Staging: modest footprint, two instances for basic HA validation.
  instance_type    = "t3.small"
  instance_count   = 2
  ami_id           = "ami-0c55b159cbfafe1f0"
  root_volume_size = 20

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
        cidr_blocks = ["10.20.0.0/16"]
      }
    ] : [],
  )

  tags = merge(local.project.locals.tags, {
    Environment = local.env_tier
  })
}
