locals {
  root_dir = get_parent_terragrunt_dir()

  # Safely load the YAML files
  account_vars = yamldecode(file(find_in_parent_folders("account.yaml", "${local.root_dir}/empty.yaml")))
  region_vars  = yamldecode(file(find_in_parent_folders("region.yaml", "${local.root_dir}/empty.yaml")))
  env_vars     = yamldecode(file(find_in_parent_folders("env.yaml", "${local.root_dir}/empty.yaml")))

  # Extract variables safely using try() to prevent crashes
  # It checks for a flat key first, then a nested key, then falls back to a default.
  account_id   = try(local.account_vars.aws_account_id, try(local.account_vars.locals.aws_account_id, "619891987476"))
  aws_region   = try(local.region_vars.aws_region, try(local.region_vars.locals.aws_region, "ap-southeast-1"))
  environment  = try(local.env_vars.environment, try(local.env_vars.locals.environment, "prod"))
  
  project_name = "shopping-cart-spboot"
}

# Generate an AWS provider block for all child modules
generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "aws" {
  region = "${local.aws_region}"
  allowed_account_ids = ["${local.account_id}"]
  
  default_tags {
    tags = {
      Project     = "${local.project_name}"
      Environment = "${local.environment}"
      ManagedBy   = "Terragrunt"
    }
  }
}
EOF
}

# Configure Terragrunt to automatically store tfstate files in an S3 bucket
remote_state {
  backend = "s3"
  config = {
    encrypt        = true
    bucket         = "${local.project_name}-tf-state-${local.account_id}-${local.aws_region}"
    key            = "${path_relative_to_include()}/terraform.tfstate"
    region         = local.aws_region
    
    # Replaced dynamodb_table with the modern Terraform lock method
    use_lockfile   = true 
    
    skip_bucket_versioning         = false
    skip_bucket_ssencryption       = false
    skip_bucket_enforced_tls       = false
  }
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
}