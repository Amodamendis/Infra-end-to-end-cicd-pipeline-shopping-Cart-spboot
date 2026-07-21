terraform {
  source = "tfr:///terraform-aws-modules/security-group/aws?version=5.1.0"
}

# Automatically find and inherit the root terragrunt.hcl configuration
include {
  path = find_in_parent_folders()
}

# Tell Terragrunt to fetch the outputs from the VPC module
dependency "vpc" {
  config_path = "../vpc"
}

inputs = {
  name        = "shopping-cart-pipeline-sg"
  description = "Security group for Jenkins, Nexus, and K8s components"
  vpc_id      = dependency.vpc.outputs.vpc_id

  # Open rules to 0.0.0.0/0 (Internet) as requested. 
  ingress_with_cidr_blocks = [

    {
      rule        = "all-all"
      description = "Allow all internal VPC traffic"
      cidr_blocks = dependency.vpc.outputs.vpc_cidr_block
    },
    
    { 
        from_port   = 22, 
        to_port     = 22, 
        protocol    = "tcp", 
        description = "SSH Access", 
        cidr_blocks = "0.0.0.0/0" 
    },
    
    { 
        from_port   = 80, 
        to_port     = 80, 
        protocol    = "tcp", 
        description = "HTTP Access", 
        cidr_blocks = "0.0.0.0/0" 
    },

    { 
        from_port   = 443, 
        to_port     = 443, 
        protocol    = "tcp", 
        description = "HTTPS Access", 
        cidr_blocks = "0.0.0.0/0" 
    },

    {   from_port   = 25, 
        to_port     = 25, 
        protocol    = "tcp", 
        description = "SMTP", 
        cidr_blocks = "0.0.0.0/0" 
    },

    {   from_port   = 465, 
        to_port     = 465, 
        protocol    = "tcp", 
        description = "SMTPS", 
        cidr_blocks = "0.0.0.0/0" 
    },

    {   from_port   = 6443, 
        to_port     = 6443, 
        protocol    = "tcp", 
        description = "Kubernetes API Server", 
        cidr_blocks = "0.0.0.0/0" 
    },
    
    # Custom Port Ranges
    {   from_port   = 3000, 
        to_port     = 10000, 
        protocol    = "tcp", 
        description = "Custom TCP Apps (Jenkins/Nexus/Sonar)", 
        cidr_blocks = "0.0.0.0/0" 
    },

    {   from_port   = 30000, 
        to_port     = 32768, 
        protocol    = "tcp", 
        description = "Kubernetes NodePort Range", 
        cidr_blocks = "0.0.0.0/0" 
    },
  ]

  # Allow all internal communication between nodes using this Security Group
  ingress_with_self = [
    {
      rule        = "all-all"
      description = "Allow all node-to-node internal cluster traffic"
    }
  ]

  # Allow all outbound traffic
  egress_rules = ["all-all"]
}