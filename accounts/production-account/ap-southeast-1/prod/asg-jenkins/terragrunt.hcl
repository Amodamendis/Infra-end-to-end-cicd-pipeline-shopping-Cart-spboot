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
  name = "shopping-cart-jenkins-asg" # (Keep as "shopping-cart-nexus-asg" in the Nexus file)

  min_size                  = 1
  max_size                  = 1
  desired_capacity          = 1
  vpc_zone_identifier       = dependency.vpc.outputs.public_subnets
  
  image_id                  = "ami-0df7a207adb9748c7" 
  instance_type             = "t3.small"
  
  create_iam_instance_profile = false
  iam_instance_profile_name   = dependency.iam.outputs.iam_instance_profile_name
  
  
  # Network Interfaces block forces a Public IP so SSM can reach the internet
  network_interfaces = [
    {
      delete_on_termination       = true
      device_index                = 0
      associate_public_ip_address = true
      security_groups             = [dependency.sg.outputs.security_group_id]
    }
  ]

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

  # Startup script to ensure the SSM Agent is installed and running
  user_data = base64encode(<<-EOF
    #!/bin/bash
    sudo snap install amazon-ssm-agent --classic
    sudo systemctl enable snap.amazon-ssm-agent.amazon-ssm-agent.service
    sudo systemctl start snap.amazon-ssm-agent.amazon-ssm-agent.service
  EOF
  )
}