<<<<<<< HEAD
# Cost Control

This project was designed to demonstrate real AWS infrastructure while keeping cost exposure low. The goal was not to build the most production-ready WordPress platform, but to show cost-aware infrastructure decisions, clear trade-offs, and safe cleanup practices while working with Terraform.

## Cost Control Approach

The project follows three cost-control principles:

1. **Keep the architecture intentionally small**
   - Use only the resources needed to demonstrate Terraform, AWS networking, EC2 provisioning and WordPress bootstrapping.

2. **Avoid expensive always-on managed services**
   - Avoid NAT Gateway, Application Load Balancer, RDS and Route 53 for the assignment version.

3. **Make the environment easy to destroy**
   - Keep all infrastructure under Terraform control so the environment can be removed with a single command when testing is complete.

```bash
terraform destroy
```

## Cost-Aware Design Decisions

| Decision | Cost Benefit | Trade-Off |
|---|---|---|
| Single EC2 instance | Avoids multiple servers, load balancers and managed database costs | No high availability |
| `t3.micro` instance type | Keeps compute cost low for a learning environment | Limited CPU and memory |
| Local MariaDB on EC2 | Avoids the extra cost of RDS | Database is tied to the EC2 instance |
| Single public subnet | Avoids NAT Gateway and multi-AZ networking costs | Less production-like network design |
| No Elastic IP | Avoids unused static IP charges | Public IP changes when the instance is replaced |
| 20GB gp3 root volume | Keeps storage small while giving WordPress enough disk space | No separate data volume or snapshot strategy |
| No ALB | Avoids load balancer hourly charges | No managed HTTPS entry point or traffic distribution |
| No Route 53 | Avoids DNS hosted zone costs | Site is accessed directly through the public IP |
| Terraform-managed lifecycle | Makes cleanup repeatable and reduces orphaned resources | Requires discipline to run destroy after testing |

## Resources That May Incur Cost

The main chargeable resources in this project are:

- EC2 instance runtime
- EBS root volume storage
- Public IPv4 address usage
- Data transfer out to the internet
- CloudWatch default metrics and logs, depending on usage

The highest risk for accidental cost is leaving the EC2 instance and public IPv4 address running after testing.

## Cost Risk Register

| Cost Risk | Impact | Control |
|---|---|---|
| EC2 left running overnight | Ongoing compute cost | Destroy environment after testing |
| Public IPv4 address usage | Hourly public IPv4 charge | Avoid Elastic IP and destroy unused instances |
| EBS volume left behind | Storage cost | Let Terraform manage volume lifecycle |
| Failed test instances left running | Duplicate compute cost | Use Terraform state and AWS Console checks to confirm cleanup |
| Adding NAT Gateway later | High hourly cost compared with this project | Avoid NAT Gateway in the assignment architecture |
| Adding RDS later | Additional managed database cost | Keep MariaDB local for the learning version |
| Manual console resources | Orphaned resources outside Terraform | Create infrastructure only through Terraform |

## Cleanup Process

When testing is complete, the environment should be destroyed with Terraform:

```bash
terraform destroy
```

After destroying, I would also verify in the AWS Console that the following have been removed:

- EC2 instance
- EBS volume
- Security group
- Route table
- Subnet
- Internet Gateway
- VPC

This reduces the risk of orphaned resources continuing to generate cost.

## Tagging for Cost Visibility

All major resources are tagged using common Terraform tags:

```hcl
Project     = var.project_name
Environment = var.environment
ManagedBy   = "Terraform"
```

These tags improve traceability and make it easier to identify which resources belong to this project. In a larger environment, the same tagging approach could support cost allocation, ownership tracking and environment-level reporting.

## Development Cost Controls

During development, I controlled costs by:

- Using a small EC2 instance type
- Avoiding managed services that were outside the assignment scope
- Replacing only the EC2 instance when debugging user-data changes
- Avoiding manual duplicate resources in the AWS Console
- Using Terraform outputs to verify infrastructure instead of creating test resources manually
- Destroying or replacing failed infrastructure rather than leaving it running
- Keeping screenshots as evidence so the environment does not need to remain online permanently

## Why Higher-Cost Services Were Avoided

Several AWS services would improve production quality but were intentionally excluded from this version.

| Service Not Used | Reason Excluded |
|---|---|
| RDS | Better for production databases, but unnecessary cost for this assignment |
| Application Load Balancer | Useful for HTTPS and scaling, but adds hourly cost |
| NAT Gateway | Useful for private subnet outbound access, but expensive for a small demo |
| Route 53 | Useful for custom DNS, but not required for proving the deployment |
| Auto Scaling Group | Useful for resilience, but unnecessary for a single-instance learning project |
| Secrets Manager | Better for production secrets, but adds complexity and small additional cost |

## Production Cost Improvements

For a production-grade version, I would add stronger cost governance:

- AWS Budgets with alerts
- Cost allocation tags
- CloudWatch-based right-sizing decisions
- Separate development and production environments
- Scheduled shutdown for non-production resources
- Remote Terraform state with controlled access
- Pull request checks for Terraform plans before deployment
- Periodic review of unused EBS volumes, snapshots and public IPs
- Savings Plans or Reserved Instances for predictable long-running workloads

## Assignment vs Production View

This project is intentionally cost-optimised for a learning environment. It proves the core workflow:

- Define infrastructure in Terraform
- Deploy repeatable AWS networking and compute resources
- Bootstrap WordPress automatically
- Validate the running application
- Destroy the environment safely

A production version would require stronger availability, security, monitoring and backup controls, but those additions would also increase cost. For this assignment, the architecture keeps the cost surface small while still demonstrating practical cloud infrastructure skills.

## Summary

The cost-control strategy balances hands-on AWS learning with responsible resource usage. By using a small Terraform-managed architecture, avoiding unnecessary managed services, applying clear tags, and documenting cleanup steps, the project demonstrates not only how to deploy infrastructure, but also how to manage the cost and operational risk of that infrastructure.
=======
# Cost Control

This project was designed to demonstrate real AWS infrastructure while keeping cost exposure low. The goal was not to build the most production-ready WordPress platform, but to show cost-aware infrastructure decisions, clear trade-offs, and safe cleanup practices while working with Terraform.

## Cost Control Approach

The project follows three cost-control principles:

1. **Keep the architecture intentionally small**
   - Use only the resources needed to demonstrate Terraform, AWS networking, EC2 provisioning and WordPress bootstrapping.

2. **Avoid expensive always-on managed services**
   - Avoid NAT Gateway, Application Load Balancer, RDS and Route 53 for the assignment version.

3. **Make the environment easy to destroy**
   - Keep all infrastructure under Terraform control so the environment can be removed with a single command when testing is complete.

```bash
terraform destroy
```

## Cost-Aware Design Decisions

| Decision | Cost Benefit | Trade-Off |
|---|---|---|
| Single EC2 instance | Avoids multiple servers, load balancers and managed database costs | No high availability |
| `t3.micro` instance type | Keeps compute cost low for a learning environment | Limited CPU and memory |
| Local MariaDB on EC2 | Avoids the extra cost of RDS | Database is tied to the EC2 instance |
| Single public subnet | Avoids NAT Gateway and multi-AZ networking costs | Less production-like network design |
| No Elastic IP | Avoids unused static IP charges | Public IP changes when the instance is replaced |
| 20GB gp3 root volume | Keeps storage small while giving WordPress enough disk space | No separate data volume or snapshot strategy |
| No ALB | Avoids load balancer hourly charges | No managed HTTPS entry point or traffic distribution |
| No Route 53 | Avoids DNS hosted zone costs | Site is accessed directly through the public IP |
| Terraform-managed lifecycle | Makes cleanup repeatable and reduces orphaned resources | Requires discipline to run destroy after testing |

## Resources That May Incur Cost

The main chargeable resources in this project are:

- EC2 instance runtime
- EBS root volume storage
- Public IPv4 address usage
- Data transfer out to the internet
- CloudWatch default metrics and logs, depending on usage

The highest risk for accidental cost is leaving the EC2 instance and public IPv4 address running after testing.

## Cost Risk Register

| Cost Risk | Impact | Control |
|---|---|---|
| EC2 left running overnight | Ongoing compute cost | Destroy environment after testing |
| Public IPv4 address usage | Hourly public IPv4 charge | Avoid Elastic IP and destroy unused instances |
| EBS volume left behind | Storage cost | Let Terraform manage volume lifecycle |
| Failed test instances left running | Duplicate compute cost | Use Terraform state and AWS Console checks to confirm cleanup |
| Adding NAT Gateway later | High hourly cost compared with this project | Avoid NAT Gateway in the assignment architecture |
| Adding RDS later | Additional managed database cost | Keep MariaDB local for the learning version |
| Manual console resources | Orphaned resources outside Terraform | Create infrastructure only through Terraform |

## Cleanup Process

When testing is complete, the environment should be destroyed with Terraform:

```bash
terraform destroy
```

After destroying, I would also verify in the AWS Console that the following have been removed:

- EC2 instance
- EBS volume
- Security group
- Route table
- Subnet
- Internet Gateway
- VPC

This reduces the risk of orphaned resources continuing to generate cost.

## Tagging for Cost Visibility

All major resources are tagged using common Terraform tags:

```hcl
Project     = var.project_name
Environment = var.environment
ManagedBy   = "Terraform"
```

These tags improve traceability and make it easier to identify which resources belong to this project. In a larger environment, the same tagging approach could support cost allocation, ownership tracking and environment-level reporting.

## Development Cost Controls

During development, I controlled costs by:

- Using a small EC2 instance type
- Avoiding managed services that were outside the assignment scope
- Replacing only the EC2 instance when debugging user-data changes
- Avoiding manual duplicate resources in the AWS Console
- Using Terraform outputs to verify infrastructure instead of creating test resources manually
- Destroying or replacing failed infrastructure rather than leaving it running
- Keeping screenshots as evidence so the environment does not need to remain online permanently

## Why Higher-Cost Services Were Avoided

Several AWS services would improve production quality but were intentionally excluded from this version.

| Service Not Used | Reason Excluded |
|---|---|
| RDS | Better for production databases, but unnecessary cost for this assignment |
| Application Load Balancer | Useful for HTTPS and scaling, but adds hourly cost |
| NAT Gateway | Useful for private subnet outbound access, but expensive for a small demo |
| Route 53 | Useful for custom DNS, but not required for proving the deployment |
| Auto Scaling Group | Useful for resilience, but unnecessary for a single-instance learning project |
| Secrets Manager | Better for production secrets, but adds complexity and small additional cost |

## Production Cost Improvements

For a production-grade version, I would add stronger cost governance:

- AWS Budgets with alerts
- Cost allocation tags
- CloudWatch-based right-sizing decisions
- Separate development and production environments
- Scheduled shutdown for non-production resources
- Remote Terraform state with controlled access
- Pull request checks for Terraform plans before deployment
- Periodic review of unused EBS volumes, snapshots and public IPs
- Savings Plans or Reserved Instances for predictable long-running workloads

## Assignment vs Production View

This project is intentionally cost-optimised for a learning environment. It proves the core workflow:

- Define infrastructure in Terraform
- Deploy repeatable AWS networking and compute resources
- Bootstrap WordPress automatically
- Validate the running application
- Destroy the environment safely

A production version would require stronger availability, security, monitoring and backup controls, but those additions would also increase cost. For this assignment, the architecture keeps the cost surface small while still demonstrating practical cloud infrastructure skills.

## Summary

The cost-control strategy balances hands-on AWS learning with responsible resource usage. By using a small Terraform-managed architecture, avoiding unnecessary managed services, applying clear tags, and documenting cleanup steps, the project demonstrates not only how to deploy infrastructure, but also how to manage the cost and operational risk of that infrastructure.
>>>>>>> 027bade (Add manual Terraform plan workflow and document demo credentials)
