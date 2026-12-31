
output "vpc_id" {

  description = "VPC ID passed into the networking module"

  value = var.vpc_id

}



output "subnet_id" {

  description = "ID of the created public subnet"

  value = aws_subnet.public_subnet.id

}



output "igw_id" {

  description = "ID of the attached Internet Gateway"

  value = aws_internet_gateway.igw.id

}



output "route_table_id" {

  description = "ID of the VPC default/main route table"

  value = aws_default_route_table.main_rtb.id

}

