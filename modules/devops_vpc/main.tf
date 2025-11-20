variable "region" {}
variable "devops_ami" {}
variable "perimeter_tgw_id" { type = string, default = "" }

resource "aws_vpc" "devops" {
  cidr_block = "100.126.100.0/24"
  tags = { Name = "vpc-devops" }
}

# devops subnet
module "devops_subnet" {
  source = "../subnet"
  vpc_id = aws_vpc.devops.id
  cidr_block = "100.126.100.0/27"
  name = "devops-subnet"
  routes = [
    # this will be filled: route to transit gateway (if provided) else nothing
  ]
}

# tgwa subnet (for TGW attachment)
module "tgwa_subnet" {
  source = "../subnet"
  vpc_id = aws_vpc.devops.id
  cidr_block = "100.126.100.240/28"
  name = "devops-tgwa"
}

# TGW attachment (assuming TGW already exists in perimeter)
resource "aws_ec2_transit_gateway_vpc_attachment" "attach" {
  count = var.perimeter_tgw_id != "" ? 1 : 0
  transit_gateway_id = var.perimeter_tgw_id
  vpc_id             = aws_vpc.devops.id
  subnet_ids         = [module.tgwa_subnet.subnet_id]
}

# SSM Endpoints in devops VPC (interface endpoints)
module "ssm_endpoints" {
  source = "../ssm_endpoint"
  vpc_id = aws_vpc.devops.id
  subnet_ids = [module.devops_subnet.subnet_id]
}

# EC2 instance (private only)
module "ec2" {
  source = "../ec2_devops"
  subnet_id = module.devops_subnet.subnet_id
  ami = var.devops_ami
}
