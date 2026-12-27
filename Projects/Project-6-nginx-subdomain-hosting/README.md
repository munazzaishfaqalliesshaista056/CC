Yeh aapka final, clean `README.md` hai — seedha copy karke GitHub par `Projects/Project-6-nginx-subdomain-hosting/README.md` mein paste kar dein (sirf copy karne wala code block clean rakha hai taake markdown kharab na ho):

```markdown
# Project 6: Three Websites on One EC2 Instance with Nginx Subdomains

* **Group Members:** Munazza Ishfaq Allies Shaista (`fa24b1-se-056`), Hifza Shakeel (`fa24b1-se-052`)
* **Course:** Cloud Computing • Computer Communication & Networks (BSE-V)
* **Submitted To:** Sir Waqas Saleem
* **Institution:** Fatima Jinnah Women University — Department of Software Engineering
* **Stack:** AWS (VPC, Ubuntu 22.04 LTS EC2), Terraform, Ansible Roles, Nginx

## Overview & Architecture
This project hosts three independent, color-themed static websites at the root path (`/`) on a single Ubuntu 22.04 LTS EC2 instance (`t3.micro`) running one Nginx service on HTTP port 80.

* **Terraform (Infrastructure Layer):** Provisions a custom VPC (`10.60.0.0/16`) with DNS support and DNS hostnames enabled, a public subnet (`10.60.1.0/24`), an Internet Gateway, a public route table (`0.0.0.0/0 -> IGW`), a restricted Security Group (SSH 22 and HTTP 80 limited to `/32` CIDRs), an SSH key pair, and one tagged EC2 instance.
* **Ansible (Configuration Layer):** Updates `/etc/hosts` on the Ubuntu controller, installs and enables Nginx, deploys the three static websites with least-privilege permissions (`0755` directories / `0644` files), renders virtual hosts and the 404 fallback from Jinja2 templates (`vhost.conf.j2` and `default-404.conf.j2`), validates syntax (`nginx -t`), and reloads Nginx via an idempotent handler.

## Subdomains & Document Roots

| Subdomain URL | Purpose | Visual Theme | Document Root | Verification Marker |
| :--- | :--- | :--- | :--- | :--- |
| `http://site1.project6.test/` | Student Portfolio | Blue / Indigo Gradient | `/var/www/project6/site1` | `PROJECT6-SITE1` |
| `http://site2.project6.test/` | Course Information | Emerald / Teal Gradient | `/var/www/project6/site2` | `PROJECT6-SITE2` |
| `http://site3.project6.test/` | Help & Support | Sunset Orange / Amber | `/var/www/project6/site3` | `PROJECT6-SITE3` |
| Unknown Host / IP | Fallback Handler | Rejected | `default_server` | `HTTP 404 Not Found` |

## Repository Structure

```text
Project-6-nginx-subdomain-hosting/
├── ansible/
│   ├── group_vars/all.yml
│   ├── playbooks/site.yml
│   └── roles/nginx_sites/
│       ├── files/site1..3/index.html
│       ├── handlers/main.yml
│       ├── tasks/main.yml
│       └── templates/{vhost.conf.j2,default-404.conf.j2}
├── report/
├── screenshots/
├── scripts/verify-sites.sh
└── terraform/
    ├── main.tf
    ├── outputs.tf
    └── modules/{network,web}/

```

## Name Resolution Method

Local `/etc/hosts` entries (or `curl --resolve`) map all three RFC 2606 `.test` subdomains to the same EC2 public IPv4 address. On HTTP port 80, Nginx inspects the `Host` header, matches the corresponding `server_name` block, and serves files from that site's isolated document root. Any unconfigured hostname or direct IP request hits `00-default-404.conf` and returns `HTTP 404`.

## One-Command Deployment

Terraform automatically generates `ansible/inventory.ini`, waits for SSH and `cloud-init` readiness via `remote-exec`, triggers the Ansible playbook, and executes `scripts/verify-sites.sh`.

```bash
terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform init
terraform -chdir=terraform validate
terraform -chdir=terraform apply -auto-approve

```

## Verification & Change Drill

Run the automated verification script to confirm all three subdomains return `HTTP 200` with their unique markers and `unknown.project6.test` returns `HTTP 404`:

```bash
bash scripts/verify-sites.sh <EC2_PUBLIC_IP>

```

Independent site isolation was verified by updating only `ansible/roles/nginx_sites/files/site2/index.html`, re-running Ansible (`changed=1`), and comparing SHA-256 hashes before and after—confirming only Site 2 changed while Site 1 and Site 3 remained byte-for-byte identical.

## Per-Site Logging & Idempotency

Each virtual host writes to its own dedicated log files under `/var/log/nginx/` (`site1_access.log`, `site2_access.log`, `site3_access.log`, and matching error logs). Re-running the playbook with no changes confirmed `changed=0` across all tasks.

## Security Choices

* **Network Least Privilege:** Security Group inbound rules for SSH (port 22) and HTTP (port 80) are restricted to authorized `/32` IPv4 addresses instead of `0.0.0.0/0`.
* **File Permissions:** Web files under `/var/www/project6/site1..3` use ownership `www-data:www-data` with mode `0755` for directories and `0644` for files.
* **Secret Hygiene:** SSH private keys (`~/.ssh/project6_key`), `terraform.tfvars`, `*.tfstate`, `.terraform/`, and the auto-generated `ansible/inventory.ini` are excluded via `.gitignore`.

## Limitations

This lab intentionally uses plain HTTP (port 80) and local `.test` hostnames without AWS Route 53 or TLS certificates. Production hosting would require a registered domain, public DNS records (`A`/`CNAME`), and HTTPS via Let's Encrypt or AWS ACM.

## Resource Cleanup

After verification, destroy all AWS resources and remove local `/etc/hosts` entries:

```bash
terraform -chdir=terraform destroy -auto-approve
sudo sed -i '/project6\.test/d' /etc/hosts

```

```

```
