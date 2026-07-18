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

  min_size                  = 1
  max_size                  = 1
  desired_capacity          = 1
  vpc_zone_identifier       = dependency.vpc.outputs.public_subnets
  
  image_id                  = "ami-0df7a207adb9748c7" 
  instance_type             = "t3.small"
  
  # v8.0.0 syntax for attaching an existing IAM profile
  create_iam_instance_profile = false
  iam_instance_profile_name   = dependency.iam.outputs.iam_instance_profile_name
  
  security_groups             = [dependency.sg.outputs.security_group_id]

  # v8.0.0 syntax for root EBS volumes
  block_device_mappings = [
    {
      device_name = "/dev/sda1"
      ebs = {
        volume_size           = 30
        volume_type           = "gp3"
        encrypted             = true
        delete_on_termination = true
      }
    }
  ]
}