variable "subnet_id" {}
variable "ami" {}
variable "instance_type" { default = "t2.micro" }

resource "aws_iam_role" "ssm_role" {
  name = "devops-ssm-role-${substr(md5(timestamp()),0,6)}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{ Action = "sts:AssumeRole", Effect = "Allow", Principal = { Service = "ec2.amazonaws.com" } }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm_attach" {
  role       = aws_iam_role.ssm_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "profile" {
  name = "devops-ssm-profile-${substr(md5(timestamp()),0,6)}"
  role = aws_iam_role.ssm_role.name
}

resource "aws_instance" "devops" {
  ami           = var.ami
  instance_type = var.instance_type
  subnet_id     = var.subnet_id
  associate_public_ip_address = false
  iam_instance_profile = aws_iam_instance_profile.profile.name
  tags = { Name = "devops-vm" }

  # user_data optional: install/update stuff, enable SSM agent if not preinstalled
  user_data = <<-EOF
              #!/bin/bash
              # minimal bootstrap, don't overdo it for test
              yum update -y || true
              EOF
}

output "private_ip" { value = aws_instance.devops.private_ip }
