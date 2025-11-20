variable "region" { type = string, default = "ap-southeast-1" }
variable "devops_ami" { type = string, description = "AMI for ec2 (SSM agent included)" }
variable "perimeter_tgw_id" { type = string, description = "Transit Gateway id (from perimeter) or empty" , default = "" }
