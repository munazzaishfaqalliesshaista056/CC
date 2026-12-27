
output "vpc_id"            { value = module.network.vpc_id }

output "security_group_id" { value = module.network.security_group_id }

output "instance_id"       { value = module.web.instance_id }

output "public_ip"         { value = module.web.public_ip }

output "public_dns"        { value = module.web.public_dns }

