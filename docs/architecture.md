# Architecture

This project provisions a single-instance WordPress environment on AWS using Terraform. The aim is to demonstrate Infrastructure as Code fundamentals, AWS networking, secure access control, EC2 bootstrapping, and repeatable deployment practices.

## High-Level Overview

The architecture uses a custom VPC with a public subnet. An EC2 instance is launched inside the subnet and configured through a user-data bootstrap script to install Apache, PHP, MariaDB and WordPress.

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
Security Group
    |
    v
EC2 Instance
    |
    v
Apache + PHP + WordPress + MariaDB
```

## AWS Architecture Diagram

![AWS Architecture Diagram](../screenshots/08-aws-architecture-diagram.png)

## Traffic Flow

1. A user accesses the WordPress public URL over HTTP.
2. Traffic enters the VPC through the Internet Gateway.
3. The public route table sends internet traffic to and from the public subnet.
4. The security group allows inbound HTTP traffic on port 80.
5. The EC2 instance serves WordPress using Apache and PHP.
6. WordPress stores its data in a local MariaDB database running on the same instance.

## AWS Resources Provisioned

Terraform creates and manages the following AWS resources:

- Custom VPC
- Public subnet
- Internet Gateway
- Public route table
- Route table association
- Security group
- EC2 instance
- Encrypted gp3 root EBS volume

## Security Design

The security group follows a basic least-access approach for this assignment:

- HTTP on port 80 is open to the public so the WordPress site can be accessed from a browser.
- SSH on port 22 is restricted to a trusted `/32` IP address.
- The EC2 root volume is encrypted.
- Sensitive local files such as `terraform.tfvars` and Terraform state files are excluded from Git.

This keeps the project accessible for testing while avoiding unnecessarily open SSH access.

## Bootstrapping Process

The EC2 instance is configured using a user-data script located at:

```text
scripts/wordpress.sh
```

The script performs the following actions on first boot:

- Updates system packages
- Installs Apache, PHP, MariaDB and WordPress dependencies
- Starts and enables Apache and MariaDB
- Creates a local WordPress database and database user
- Downloads and deploys WordPress into `/var/www/html`
- Creates `wp-config.php`
- Applies file permissions
- Runs health checks for Apache, MariaDB and local HTTP response

This makes the instance reproducible because the application configuration is automated rather than completed manually through the AWS console.

## Design Trade-Offs

This project intentionally uses a single EC2 instance to keep the scope focused on Terraform fundamentals and infrastructure bootstrapping.

| Design Choice | Reason |
|---|---|
| Single EC2 instance | Keeps the assignment simple and cost controlled |
| Local MariaDB | Avoids adding managed database complexity too early |
| Public subnet | Allows direct browser access for testing |
| User data bootstrap | Demonstrates automated server provisioning |
| Encrypted root volume | Adds a basic security control |
| Restricted SSH access | Reduces exposure compared with open SSH |

## Production Improvements

For a production-grade version, I would improve the architecture by adding:

- Amazon RDS for managed database hosting
- Application Load Balancer for traffic distribution
- HTTPS using AWS Certificate Manager
- Route 53 DNS with a custom domain
- Private subnets for application and database layers
- Auto Scaling Group for resilience
- CloudWatch alarms and log forwarding
- AWS Secrets Manager for database credentials
- S3 remote backend with DynamoDB state locking
- CI/CD pipeline with Terraform plan checks before merge

## Summary

This architecture demonstrates a complete Infrastructure as Code workflow: Terraform provisions the AWS network and compute resources, while the EC2 user-data script automates WordPress installation. The final result is a reproducible WordPress deployment that can be created, validated, accessed publicly, and destroyed using Terraform.