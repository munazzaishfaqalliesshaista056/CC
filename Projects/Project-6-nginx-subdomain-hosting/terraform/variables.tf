
variable "aws_region"       { default = "ap-southeast-1" }

variable "project_name"     { default = "project6-nginx-subdomains" }

variable "environment"      { default = "lab" }

variable "owner"            { type = string }

variable "vpc_cidr"         { default = "10.60.0.0/16" }

variable "subnet_cidr"      { default = "10.60.1.0/24" }

variable "az"               { default = "ap-southeast-1a" }

variable "instance_type"    { default = "t3.micro" }

variable "admin_cidr"       { type = string }

variable "http_cidr"        { type = string }

variable "public_key_path"  { default = "~/.ssh/project6_key.pub" }

variable "private_key_path" { default = "~/.ssh/project6_key" }

