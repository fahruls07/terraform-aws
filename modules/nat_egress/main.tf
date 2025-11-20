variable "vpc_id" {}
variable "subnet_id" {}

resource "aws_eip" "nat_eip" {
  vpc = true
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = var.subnet_id
  depends_on    = []
  tags = { Name = "perimeter-nat" }
}
