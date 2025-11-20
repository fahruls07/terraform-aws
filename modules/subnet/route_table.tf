resource "aws_route_table" "this" {
  vpc_id = var.vpc_id
  tags   = { Name = "${var.name}-rt" }
}

resource "aws_route" "default" {
  for_each = { for r in var.routes : "${r.cidr}-${r.target}" => r }
  route_table_id         = aws_route_table.this.id
  cidr_block             = each.value.cidr
  gateway_id             = each.value.target == "igw" ? each.value.target : null
  nat_gateway_id         = lookup(each.value, "nat_gateway_id", null)
  transit_gateway_id     = lookup(each.value, "transit_gateway_id", null)
}

resource "aws_route_table_association" "this" {
  subnet_id      = aws_subnet.this.id
  route_table_id = aws_route_table.this.id
}
