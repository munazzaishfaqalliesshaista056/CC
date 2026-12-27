# Project 6: Three Websites on One EC2 Instance with Nginx Subdomains

- **Group Members:** Munazza Ishfaq Allies Shaista (`fa24b1-se-056`), Hifza Shakeel (`fa24b1-se-052`)
- **Stack:** AWS (VPC, EC2 Ubuntu 22.04), Terraform, Ansible, Nginx

## Subdomains & Document Roots
| Subdomain | Purpose | Document Root | Marker |
|---|---|---|---|
| `http://site1.project6.test/` | Portfolio | `/var/www/project6/site1` | `PROJECT6-SITE1` |
| `http://site2.project6.test/` | Course Info | `/var/www/project6/site2` | `PROJECT6-SITE2` |
| `http://site3.project6.test/` | Help & Support | `/var/www/project6/site3` | `PROJECT6-SITE3` |
| Unknown Host / IP | Fallback | `default_server` | HTTP 404 |

## Deployment (One Command)
```bash
terraform -chdir=terraform apply -auto-approve
