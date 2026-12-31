```markdown
# Assignment 02: Multi-Tier Web Stack with Terraform and Nginx

## 1. Architecture Overview
This project deploys a multi-tier, load-balanced web stack on AWS (`ap-southeast-1`, Availability Zone `ap-southeast-1a`) using Terraform modules.

```text
Client
  │
  │ HTTPS (TCP 443)
  ▼
[Internet Gateway] ── (VPC Default Route Table: 0.0.0.0/0 -> IGW)
  │
  ▼
[Public Subnet: 10.0.10.0/24 in VPC 10.0.0.0/16]
  └── Nginx Reverse Proxy (cc-a02-nginx-proxy)
        ├── HTTP 80 (Private IP) ──► web-1 (Primary - Apache/IMDSv2)
        ├── HTTP 80 (Private IP) ──► web-2 (Primary - Apache/IMDSv2)
        └── HTTP 80 (Private IP) ──► web-3 (Backup  - Apache/IMDSv2)

```

### VPC and Networking Design

* **Root VPC (`aws_vpc.myapp_vpc`):** Created in root `main.tf` with CIDR `10.0.0.0/16`, DNS support enabled, and DNS hostnames enabled.
* **Module Passing:** Root `main.tf` passes `aws_vpc.myapp_vpc.id` as `vpc_id` and `aws_vpc.myapp_vpc.default_route_table_id` as `default_route_table_id` into `modules/networking/`.
* **Internet Routing:** The networking module attaches an Internet Gateway (`aws_internet_gateway.igw`) to the VPC and manages the VPC's main route table using `aws_default_route_table` with a default route (`0.0.0.0/0`) targeting the Internet Gateway. The public subnet (`10.0.10.0/24`) uses this main route table to route internet traffic.

## 2. Prerequisites

* AWS account with permissions to create and delete VPC, EC2, and Security Group resources.
* AWS CLI configured for `ap-southeast-1`.
* Terraform installed locally.
* SSH key pair (`~/.ssh/id_ed25519` and `~/.ssh/id_ed25519.pub`).
* Ubuntu Linux environment (VMware Ubuntu VM).

## 3. Deployment Instructions

```bash
cd project
cp terraform.tfvars.example terraform.tfvars
# Update terraform.tfvars with your values if needed

terraform init
terraform fmt -recursive
terraform validate
terraform plan -out=assignment02.tfplan
terraform apply assignment02.tfplan
terraform output
terraform output -json > outputs.json

```

### Cleanup

```bash
terraform destroy
terraform state list

```

## 4. Module Inputs and Outputs

| Module | Key Inputs | Outputs |
| --- | --- | --- |
| `modules/networking` | `vpc_id`, `default_route_table_id`, `subnet_cidr_block`, `availability_zone`, `env_prefix` | `vpc_id`, `subnet_id`, `igw_id`, `route_table_id` |
| `modules/security` | `vpc_id`, `env_prefix`, `my_ip` | `nginx_sg_id`, `backend_sg_id` |
| `modules/webserver` | `env_prefix`, `instance_name`, `instance_type`, `ami_id`, `availability_zone`, `subnet_id`, `security_group_id`, `public_key`, `script_path`, `instance_suffix`, `common_tags` | `instance_id`, `public_ip`, `private_ip` |

## 5. Security Group Rules

| Security Group | Inbound SSH (TCP 22) | Inbound Web Traffic | Outbound |
| --- | --- | --- | --- |
| `cc-a02-nginx-sg` | Operator public IP (`/32`) | HTTP 80 and HTTPS 443 from `0.0.0.0/0` | Allow all |
| `cc-a02-backend-sg` | Operator public IP (`/32`) | HTTP 80 **only from `cc-a02-nginx-sg`** | Allow all |

## 6. Backend Configuration

* **Bootstrap:** Each backend runs Amazon Linux 2023 x86-64 with Apache (`httpd`) installed via User Data (`scripts/apache-setup.sh`) and instance metadata fetched using IMDSv2 (`http_tokens = "required"`).
* **Upstream Load Balancing:** Nginx routes traffic over private IPs to `web-1` (`10.0.10.232:80`) and `web-2` (`10.0.10.242:80`) as primaries, with `web-3` (`10.0.10.138:80`) marked as `backup`.
* **Caching:** `proxy_cache my_cache` caches `200 OK` responses on `/` for 60 minutes. `/backend-check` disables caching (`proxy_cache off;`) to verify load balancing and failover.
* **TLS & Security:** Self-signed X.509 certificate with IP SAN (`13.212.180.82`), TLSv1.2/TLSv1.3, HTTP-to-HTTPS `301` redirect, and security headers (`X-Frame-Options`, `X-Content-Type-Options`, `Referrer-Policy`).
* **Hardening:** Custom `404`, `502`, and `503` error pages with `proxy_intercept_errors on;`, rate limiting (`limit_req_zone` / `limit_req_status 429;`), and automated backend health monitoring (`scripts/health-check.sh`) every 30 seconds.

## 7. Tests Performed

* **HTTPS & Redirect:** Verified HTTP (`80`) returns `301 Moved Permanently` to HTTPS (`443`) and TLS certificate matches the Nginx public IP SAN.
* **Load Balancing:** Sent 10 uncached requests to `/backend-check` and confirmed round-robin alternation between `web-1` and `web-2`.
* **Caching:** Sent two requests to a unique URL on `/` and confirmed `X-Cache-Status: MISS` followed by `X-Cache-Status: HIT`.
* **Backup Failover:** Stopped `httpd` on `web-1` and `web-2`, verified `web-3` (`Role: Backup`) served requests, then restarted both primaries and confirmed traffic returned to them.
* **Custom Error Pages & Rate Limiting:** Verified custom `404` and `502` responses and tested burst traffic against the rate-limited endpoint.
* **Health Monitoring:** Verified `scripts/health-check.sh` logs backend health checks and alerts on failure.

### What the Backup Test Proves & Architectural Limitation

* **What the Backup Test Proves:** Stopping Apache on both primary servers (`web-1` and `web-2`) causes Nginx to automatically route traffic to `web-3`, proving that backend failover works without manual intervention.
* **Limitation:** Having only **one Nginx proxy** in **one Availability Zone (`ap-southeast-1a`)** means both the proxy instance and the Availability Zone remain single points of failure.

## 8. Log Locations

* **Nginx Access Log:** `/var/log/nginx/access.log`
* **Nginx Error Log:** `/var/log/nginx/error.log`
* **User Data / Cloud-Init Log:** `/var/log/cloud-init-output.log`
* **Health Monitoring Log:** `/var/log/backend-health.log`

## 9. Troubleshooting

* **Terraform AMI error:** Confirm `aws_region` is `ap-southeast-1` and use an available Amazon Linux 2023 x86-64 AMI ID in `terraform.tfvars`.
* **Nginx 502 Bad Gateway:** Run `sudo nginx -t`, verify backend private IPs in the `upstream` block, ensure `httpd` is active on backends, and confirm `cc-a02-backend-sg` allows TCP 80 from `cc-a02-nginx-sg`.
* **HTTPS verification failure:** Ensure the local certificate matches the current Nginx instance's public IP SAN.
* **Cache does not show HIT:** Repeat the exact same URL with identical query string on `/` and inspect `X-Cache-Status` and `/var/log/nginx/access.log`.
* **Terraform destroy issues:** Ensure you are inside `Assignments/Assignment02/project/`, verify no other Terraform process holds a lock, and confirm with `terraform state list` and AWS CLI.

```

```
