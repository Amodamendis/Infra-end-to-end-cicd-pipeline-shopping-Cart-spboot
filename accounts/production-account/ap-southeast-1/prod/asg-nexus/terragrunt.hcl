terraform {
  source = "tfr:///terraform-aws-modules/autoscaling/aws?version=9.2.1"
}

include {
  path = find_in_parent_folders()
}

dependency "vpc" {
  config_path = "../vpc"
}

dependency "sg" {
  config_path = "../security-groups"
}

dependency "iam" {
  config_path = "../iam-roles"
}

inputs = {
  name = "shopping-cart-jenkins-asg"

  # Static size tracking (1-1-1 fleet alignment)
  min_size                  = 1
  max_size                  = 1
  desired_capacity          = 1
  vpc_zone_identifier       = dependency.vpc.outputs.public_subnets
  
  image_id                  = "ami-0df7a207adb9748c7" # Ubuntu 22.04 LTS for ap-southeast-1
  instance_type             = "t3.small"
  iam_instance_profile_name = dependency.iam.outputs.iam_instance_profile_name
  security_groups           = [dependency.sg.outputs.security_group_id]

  # Root operating system storage configuration
  root_block_device = [
    {
      device_name           = "/dev/sda1"
      volume_size           = 30
      volume_type           = "gp3"
      encrypted             = true
      delete_on_termination = true
    }
  ]
}