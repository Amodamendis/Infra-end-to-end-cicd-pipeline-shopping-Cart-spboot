include "root" {
  path = find_in_parent_folders()
}

dependency "vpc" {
  config_path = "../vpc"
}

dependency "security_groups" {
  config_path = "../security-groups"
}

dependency "iam_roles" {
  config_path = "../iam-roles"
}

terraform {
  source = "tfr:///terraform-aws-modules/autoscaling/aws?version=9.2.1"
}

inputs = {
  name = "Worker-Node-1"

  min_size                  = 1
  max_size                  = 1
  desired_capacity          = 1
  wait_for_capacity_timeout = 0
  health_check_type         = "EC2"
  
  # PLACED IN PUBLIC SUBNETS
  vpc_zone_identifier       = dependency.vpc.outputs.public_subnets
  
  network_interfaces = [
    {
      delete_on_termination       = true
      device_index                = 0
      associate_public_ip_address = true
      security_groups             = [dependency.security_groups.outputs.security_group_id]
    }
  ]

  instance_type = "t3.small"
  
  # INSERT YOUR REAL UBUNTU AMI HERE
  image_id      = "ami-0df7a207adb9748c7"

  create_iam_instance_profile = false
  iam_instance_profile_name   = dependency.iam_roles.outputs.iam_instance_profile_name

  

  block_device_mappings = [
    {
      device_name = "/dev/sda1"
      ebs = {
        volume_size           = 20
        volume_type           = "gp3"
        delete_on_termination = true
      }
    }
  ]

  tags = {
    Environment = "prod"
    Role        = "K8s-Worker"
  }
}