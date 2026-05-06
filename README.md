# Terraform WordPress AWS Deployment

This project provisions a working WordPress environment on AWS using Terraform. It demonstrates repeatable Infrastructure as Code, custom AWS networking, EC2 provisioning, automated application bootstrapping, security group design, cost-aware architecture decisions, and operational troubleshooting.

The goal was not only to deploy WordPress, but to show the end-to-end workflow expected in a real cloud environment: define infrastructure, apply it repeatably, validate the running service, troubleshoot failures using logs and system state, and document the trade-offs clearly.

---

## Tech Stack

| Category | Technology |
|---|---|
| Infrastructure as Code | Terraform |
| Cloud Provider | AWS |
| Compute | EC2 |
| Operating System | Amazon Linux 2023 |
| Networking | VPC, Public Subnet, Internet Gateway, Route Table |
| Security | Security Groups, SSH Key Pair, Restricted SSH CIDR |
| Web Server | Apache HTTP Server |
| Application Runtime | PHP |
| Database | MariaDB |
| Application | WordPress |
| Storage | Encrypted gp3 EBS root volume |
| Automation | EC2 user data / Bash |
| Validation | Terraform outputs, cloud-init logs, systemd, curl |
| CI/CD | GitHub Actions |
| Version Control | Git and GitHub |

---

## Project Overview

Terraform provisions the AWS infrastructure, while an EC2 user-data script configures the application layer on first boot.

The deployment creates:

- A custom VPC and public subnet
- Internet routing through an Internet Gateway
- A security group allowing HTTP and restricted SSH
- An Amazon Linux 2023 EC2 instance
- An encrypted gp3 root volume
- A WordPress stack using Apache, PHP and MariaDB

The final deployment was validated by loading the WordPress installation page from the EC2 public IP.

---

## Architecture

```text
User Browser
    |
    v
Public Internet
    |
    v
Internet Gateway
    |
    v
Public Route Table
    |
    v
Public Subnet
    |
    v
Security Groups
    |
    v
EC2 Instance
    |
    v
Apache + PHP + WordPress + MariaDB
```

More detail is available in:

```text
docs/architecture.md
```

---

## Validation Evidence

The deployment was validated using both Terraform outputs and runtime checks inside the EC2 instance.

| Check | Result |
|---|---|
| Terraform validation | Passed |
| EC2 instance | Running |
| Security group | HTTP 80 open, SSH 22 restricted |
| Apache service | Active |
| MariaDB service | Active |
| Local HTTP check | Returned WordPress response |
| Public browser test | WordPress install page loaded |

Evidence screenshots are stored in:

```text
screenshots/
```

---

## Screenshots

### Screenshot Index

| Screenshot | Description |
|---|---|
| [01-wordpress-install-page.png](screenshots/01-wordpress-install-page.png) | WordPress installation page loading publicly from the EC2 public IP |
| [02-terraform-output.png](screenshots/02-terraform-output.png) | Terraform outputs showing public IP, URL and AWS resource IDs |
| [03-terraform-validate.png](screenshots/03-terraform-validate.png) | Terraform validation passing successfully |
| [04-ec2-instance-running.png](screenshots/04-ec2-instance-running.png) | EC2 instance running with status checks passed |
| [05-security-group-inbound-rules.png](screenshots/05-security-group-inbound-rules.png) | Security group allowing HTTP and restricted SSH |
| [06-user-data-success-log.png](screenshots/06-user-data-success-log.png) | User-data log showing successful WordPress installation |
| [07-services-running.png](screenshots/07-services-running.png) | Apache and MariaDB confirmed active |
| [08-aws-architecture-diagram.png](screenshots/08-aws-architecture-diagram.png) | AWS architecture diagram showing VPC, public subnet, internet routing, security group, EC2 WordPress stack and encrypted EBS volume |


### WordPress Public Install Page

The WordPress installation page loaded successfully from the EC2 public IP.

![WordPress Install Page](screenshots/01-wordpress-install-page.png)

---

### Terraform Outputs

Terraform outputs expose the public IP, WordPress URL and key AWS resource IDs.

![Terraform Output](screenshots/02-terraform-output.png)

---

### Terraform Validation

The Terraform configuration validates successfully.

![Terraform Validate](screenshots/03-terraform-validate.png)

---

### EC2 Instance Running

The EC2 instance is running in AWS with status checks passing.

![EC2 Instance Running](screenshots/04-ec2-instance-running.png)

---

### Security Group Inbound Rules

The security group allows HTTP on port 80 from the public internet and restricts SSH on port 22 to a trusted IP.

![Security Group Inbound Rules](screenshots/05-security-group-inbound-rules.png)

---

### User Data Success Log

The EC2 user-data log shows WordPress installation completed successfully.

![User Data Success Log](screenshots/06-user-data-success-log.png)

---

### Apache and MariaDB Running

Both Apache and MariaDB are active on the EC2 instance.

![Services Running](screenshots/07-services-running.png)

---

### AWS Architecture Diagram

The AWS architecture diagram shows the Terraform-managed WordPress deployment, including the VPC, public subnet, route table, security group, EC2 instance, application stack and encrypted root volume.

![AWS Architecture Diagram](screenshots/08-aws-architecture-diagram.png)

---
## AWS Resources Created

Terraform provisions and manages the following AWS resources:

- Custom VPC
- Public subnet
- Internet Gateway
- Public route table
- Route table association
- Security group
- EC2 instance
- Encrypted gp3 root EBS volume

---

## Repository Structure

```text
terraform-wordpress-aws/
├── .github/
│   └── workflows/
│       └── terraform-checks.yml
├── docs/
│   ├── architecture.md
│   ├── cost-control.md
│   └── troubleshooting.md
├── screenshots/
│   ├── 01-wordpress-install-page.png
│   ├── 02-terraform-output.png
│   ├── 03-terraform-validate.png
│   ├── 04-ec2-instance-running.png
│   ├── 05-security-group-inbound-rules.png
│   ├── 06-user-data-success-log.png
│   └── 07-services-running.png
├── scripts/
│   └── wordpress.sh
├── main.tf
├── variables.tf
├── outputs.tf
├── providers.tf
├── versions.tf
├── terraform.tfvars.example
├── .gitignore
└── README.md
```

---

## Prerequisites

Before deploying, you need:

- AWS account
- AWS CLI configured locally
- Terraform installed
- Existing EC2 key pair in the same AWS region
- Your public IP address in CIDR format for SSH access

Check AWS authentication:

```bash
aws sts get-caller-identity
```

Check Terraform:

```bash
terraform version
```

---

## Configuration

Create a local `terraform.tfvars` file based on `terraform.tfvars.example`.

Example:

```hcl
aws_region         = "eu-west-2"
project_name       = "terraform-wordpress"
environment        = "dev"
instance_type      = "t3.micro"
allowed_ssh_cidr   = "YOUR_PUBLIC_IP/32"
root_volume_size   = 20
vpc_cidr           = "10.0.0.0/16"
public_subnet_cidr = "10.0.1.0/24"
availability_zone  = "eu-west-2a"
key_name           = "your-ec2-key-pair-name"
```

Do not commit `terraform.tfvars` to GitHub because it may contain local/private values.

---

## Deployment Steps

Initialise Terraform:

```bash
terraform init
```

Format the configuration:

```bash
terraform fmt
```

Validate the configuration:

```bash
terraform validate
```

Review the execution plan:

```bash
terraform plan
```

Apply the infrastructure:

```bash
terraform apply
```

Confirm with:

```text
yes
```

---

## Accessing WordPress

After deployment, Terraform outputs the WordPress public URL:

```bash
terraform output wordpress_url
```

Open the URL in a browser.

Example:

```text
http://<public-ip>/wp-admin/install.php
```

---

## Outputs

The project exposes useful Terraform outputs:

- `wordpress_public_ip`
- `wordpress_url`
- `instance_id`
- `vpc_id`
- `public_subnet_id`
- `security_group_id`

Example:

```bash
terraform output
```

---

## Security Decisions

This project applies security controls appropriate for a learning environment while still showing practical cloud security awareness.

| Control | Implementation |
|---|---|
| Restricted SSH | Port 22 is limited to a trusted `/32` IP address |
| Public web access | Port 80 is open to allow browser access to WordPress |
| Encrypted storage | The EC2 root EBS volume uses encryption |
| Key-based access | SSH access uses an EC2 key pair |
| No state/secrets in Git | `terraform.tfvars`, state files and key files are excluded from version control |

Example security group rules:

```text
HTTP  TCP  80  0.0.0.0/0
SSH   TCP  22  trusted-ip/32
```

---

## Cost Control

The project is intentionally small to reduce AWS cost exposure while still deploying real AWS infrastructure.

Cost-aware decisions include:

- Single EC2 instance
- `t3.micro` instance type
- Local MariaDB instead of RDS
- No Application Load Balancer
- No NAT Gateway
- No Elastic IP
- Small gp3 root volume
- Terraform-managed cleanup

More detail is available in:

```text
docs/cost-control.md
```

To remove all Terraform-managed infrastructure:

```bash
terraform destroy
```

---

## Troubleshooting Summary

During development, the EC2 instance initially launched but WordPress did not load.

I troubleshot the issue layer by layer:

1. Confirmed Terraform outputs
2. Checked security group rules
3. Added SSH key pair access
4. Checked Apache and MariaDB service status
5. Reviewed cloud-init and user-data logs
6. Found the local `scripts/wordpress.sh` file was empty
7. Fixed a package typo: `phjson` to `php-json`
8. Resolved an Amazon Linux 2023 `curl-minimal` conflict
9. Rebuilt the EC2 instance with corrected user data
10. Validated Apache, MariaDB and WordPress from inside the instance and from the browser

Full troubleshooting notes are available in:

```text
docs/troubleshooting.md
```

---

## GitHub Actions

This repository includes a GitHub Actions workflow:

```text
.github/workflows/terraform-checks.yml
```

The workflow runs:

- `terraform fmt -check -recursive`
- `terraform init -backend=false`
- `terraform validate`

This provides basic CI validation without requiring AWS credentials or deploying infrastructure from GitHub Actions.

---

## Scope Boundaries

This project is intentionally scoped as a single-instance learning deployment. The following features were excluded to keep the architecture cost-controlled and focused on Terraform fundamentals:

- WordPress and MariaDB run on the same EC2 instance
- No HTTPS
- No custom domain
- No load balancer
- No autoscaling
- No RDS
- No automated backup strategy
- Database credentials are defined in the user-data script for assignment simplicity
- Terraform state is local rather than stored in a remote backend

The MariaDB password is hardcoded in the EC2 user-data script for assignment simplicity. This is intentionally documented as a demo-only limitation. In a production environment, credentials should be stored in AWS Secrets Manager or SSM Parameter Store and injected securely at deployment time.

---

## Production Improvements

For a production-ready version, I would add:

- Amazon RDS for the database
- Application Load Balancer
- HTTPS using AWS Certificate Manager
- Route 53 custom domain
- Private subnets for application and database layers
- Auto Scaling Group
- CloudWatch alarms and log forwarding
- AWS Secrets Manager for credentials
- S3 remote backend with DynamoDB state locking
- CI/CD pipeline with plan review before apply
- Backup and restore strategy
- Replace hardcoded demo database credentials with AWS Secrets Manager or SSM Parameter Store

---

## Skills Demonstrated

| Area | Evidence |
|---|---|
| Infrastructure as Code | Terraform resources, variables, outputs and provider configuration |
| AWS networking | Custom VPC, public subnet, Internet Gateway, route table and security group |
| Compute provisioning | EC2 instance with Amazon Linux 2023 and encrypted gp3 root volume |
| Application bootstrapping | User-data script installing Apache, PHP, MariaDB and WordPress |
| Linux operations | systemd service checks, package troubleshooting and log inspection |
| Troubleshooting | Diagnosed issues across Terraform, SSH, cloud-init, packages and HTTP response |
| Security awareness | Restricted SSH, encrypted root volume and ignored local secrets/state |
| Cost awareness | Avoided NAT Gateway, ALB, RDS and Elastic IP for assignment scope |
| CI validation | GitHub Actions workflow for Terraform format and validation checks |
| Documentation | Architecture, cost-control and troubleshooting documentation |

---

## Cleanup

To avoid ongoing AWS charges, destroy the infrastructure when finished:

```bash
terraform destroy
```

After destruction, verify in the AWS Console that the EC2 instance, EBS volume and networking resources have been removed.

---

## Summary

This project provisions a working WordPress environment on AWS using Terraform. It shows how infrastructure can be defined, deployed, validated, troubleshot and destroyed repeatably using Infrastructure as Code.

The project also documents key trade-offs around architecture, cost, security and production readiness, making it suitable as a cloud/DevOps portfolio project.
