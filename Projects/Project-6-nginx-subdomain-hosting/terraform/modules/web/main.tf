
data "aws_ami" "ubuntu" {

  most_recent = true

  owners      = ["099720109477"] # Canonical



  filter {

    name   = "name"

    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]

  }



  filter {

    name   = "virtualization-type"

    values = ["hvm"]

  }

}



resource "aws_key_pair" "project6" {

  key_name   = "${var.project_name}-key"

  public_key = file(pathexpand(var.public_key_path))



  tags = {

    Project     = var.project_name

    Environment = var.environment

    Owner       = var.owner

  }

}



resource "aws_instance" "web" {

  ami                         = data.aws_ami.ubuntu.id

  instance_type               = var.instance_type

  subnet_id                   = var.subnet_id

  vpc_security_group_ids      = [var.security_group_id]

  key_name                    = aws_key_pair.project6.key_name

  associate_public_ip_address = true



  tags = {

    Name        = "${var.project_name}-nginx-host"

    Project     = var.project_name
    Environment = var.environment
    Owner       = var.owner
  }
}
