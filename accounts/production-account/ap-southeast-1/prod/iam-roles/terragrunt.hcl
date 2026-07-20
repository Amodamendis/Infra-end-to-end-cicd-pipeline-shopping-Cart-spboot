terraform {
  source = "tfr:///terraform-aws-modules/iam/aws//modules/iam-assumable-role?version=5.30.0"
}

# Automatically find and inherit the root terragrunt.hcl configuration
include {
  path = find_in_parent_folders()
}

inputs = {
  create_role             = true
  create_instance_profile = true
  role_name               = "shopping-cart-pipeline-role"
  role_requires_mfa       = false

  # Trust policy allowing EC2 instances to assume this role
  trusted_role_services = [
    "ec2.amazonaws.com"
  ]

  # Attach AWS managed policies for SSM (Session Manager) and Docker image pushes
  custom_role_policy_arns = [
    "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore",
    "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPowerUser",
    "arn:aws:iam::aws:policy/AWSCodeArtifactAdminAccess"
  ]
}