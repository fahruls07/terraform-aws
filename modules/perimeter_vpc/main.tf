variable "region" {}

resource "aws_vpc" "perimeter" {
  cidr_block = "100.125.100.0/24"
  tags = { Name = "vpc-perimeter" }
}

# create an egress subnet used for NAT
module "egress_subnet" {
  source = "../subnet"
  vpc_id = aws_vpc.perimeter.id
  cidr_block = "100.125.100.32/27"
  name = "perimeter-egress"
  # route to IGW will be set after IGW & NAT
  routes = []
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.perimeter.id
}

module "nat" {
  source = "../nat_egress"
  vpc_id = aws_vpc.perimeter.id
  subnet_id = module.egress_subnet.subnet_id
}

output "tgw_id" {
  value = "" # if you create TGW manually, you can fill this value ; if you want TGW via terraform, add the resource.
}

output "egress_subnet_id" {
  value = module.egress_subnet.subnet_id
}
