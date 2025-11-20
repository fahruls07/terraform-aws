resource "aws_network_acl" "this" {
  vpc_id = var.vpc_id
  tags   = { Name = "${var.name}-nacl" }
}

resource "aws_network_acl_rule" "allow_inbound_https" {
  network_acl_id = aws_network_acl.this.id
  rule_number    = 100
  egress         = false
  protocol       = "6" # tcp
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 443
  to_port        = 443
}

resource "aws_network_acl_rule" "allow_all_outbound" {
  network_acl_id = aws_network_acl.this.id
  rule_number    = 100
  egress         = true
  protocol       = "-1"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
}
# associate
resource "aws_subnet_network_acl_association" "this" {
  subnet_id       = aws_subnet.this.id
  network_acl_id  = aws_network_acl.this.id
}
