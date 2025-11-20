variable "vpc_id" {}
variable "cidr_block" {}
variable "availability_zone" { type = string, default = null }
variable "name" { type = string }
variable "routes" { type = list(object({ cidr = string, target = string })) , default = [] }