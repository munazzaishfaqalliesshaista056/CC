
module "network" {

  source       = "./modules/network"

  project_name = var.project_name

  environment  = var.environment

  owner        = var.owner

  vpc_cidr     = var.vpc_cidr

  subnet_cidr  = var.subnet_cidr

  az           = var.az

  admin_cidr   = var.admin_cidr

  http_cidr    = var.http_cidr

}



module "web" {

  source            = "./modules/web"

  project_name      = var.project_name

  environment       = var.environment

  owner             = var.owner

  instance_type     = var.instance_type

  subnet_id         = module.network.public_subnet_id

  security_group_id = module.network.security_group_id

  public_key_path   = var.public_key_path

}



resource "local_file" "ansible_inventory" {

  filename        = "${path.module}/../ansible/inventory.ini"

  file_permission = "0644"

  content         = <<-EOT

    [web]

    project6-ec2 ansible_host=${module.web.public_ip} ansible_user=ubuntu ansible_ssh_private_key_file=${pathexpand(var.private_key_path)} ansible_ssh_common_args='-o StrictHostKeyChecking=no'

    [controller]
    localhost ansible_connection=local
  EOT
}

resource "null_resource" "run_ansible_and_verify" {
  depends_on = [module.web, local_file.ansible_inventory]

  triggers = {
    instance_id = module.web.instance_id
    public_ip   = module.web.public_ip
  }

  connection {
    type        = "ssh"
    user        = "ubuntu"
    private_key = file(pathexpand(var.private_key_path))
    host        = module.web.public_ip
    timeout     = "5m"
  }

  provisioner "remote-exec" {
    inline = [
      "echo 'SSH ready on EC2!'",
      "cloud-init status --wait || true"
    ]
  }

  provisioner "local-exec" {
    working_dir = "${path.module}/../ansible"
    command     = <<-EOT
      ANSIBLE_HOST_KEY_CHECKING=False ansible-playbook -i inventory.ini playbooks/site.yml -e "ec2_public_ip=${module.web.public_ip}" && \
      bash ../scripts/verify-sites.sh "${module.web.public_ip}"
    EOT
  }
}
