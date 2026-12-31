
output "nginx_sg_id" {

  description = "Security group ID for Nginx proxy"

  value = aws_security_group.nginx_sg.id

}



output "backend_sg_id" {

  description = "Security group ID for Apache backends"

  value = aws_security_group.backend_sg.id

}

