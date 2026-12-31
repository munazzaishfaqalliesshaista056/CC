
terraform {

  required_providers {

    aws = {

      source = "hashicorp/aws"

      version = "~> 5.0"

    }

    http = {

      source = "hashicorp/http"

      version = "~> 3.4"

    }

  }

}



provider "aws" {

  region = var.aws_region

}



variable "aws_region" {

  description = "AWS region for deploying the Assignment 02 infrastructure"

  type = string

}



variable "availability_zone" {

  description = "Availability Zone for the public subnet and EC2 instances"

  type = string

}



variable "ami_id" {

  description = "Amazon Linux 2023 x86-64 AMI ID in Singapore region"

  type = string

}



variable "vpc_cidr_block" {

  description = "CIDR block for the assignment VPC"

  type = string

  validation {

    condition = can(cidrhost(var.vpc_cidr_block, 0))

    error_message = "vpc_cidr_block must be a valid IPv4 CIDR block."

  }

}



variable "subnet_cidr_block" {

  description = "CIDR block for the public subnet within the VPC"
  type        = string
  validation {
    condition     = can(cidrhost(var.subnet_cidr_block, 0))
    error_message = "subnet_cidr_block must be a valid IPv4 CIDR block."
  }
}

variable "env_prefix" {
  description = "Unique environment prefix used for tagging and resource naming"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for Nginx proxy and Apache backends"
  type        = string
}

variable "public_key" {
  description = "Path to the SSH public key file on the local Ubuntu VM"
  type        = string
}

variable "backend_servers" {
  description = "List of backend Apache server definitions"
  type = list(object({
    name        = string
    suffix      = string
    script_path = string
  }))
  validation {
    condition = (
      length(var.backend_servers) == 3 &&
      toset([for s in var.backend_servers : s.name]) == toset(["web-1", "web-2", "web-3"])
    )
    error_message = "backend_servers must contain exactly three distinct names: web-1, web-2, and web-3."
  }
}
