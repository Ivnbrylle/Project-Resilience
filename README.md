# Project Resilience: High-Availability 3-Tier AWS Infrastructure

A production-grade, fault-tolerant infrastructure deployed on AWS using Terraform. This project demonstrates a decoupled 3-tier architecture designed to survive Availability Zone (AZ) failures with automatic recovery capabilities.

## Architecture Diagram

```
                           ┌─────────────────────────────────────────────────────────────────┐
                           │                         AWS Cloud                               │
                           │                    Region: ap-southeast-1                       │
                           │  ┌─────────────────────────────────────────────────────────┐   │
                           │  │                  VPC (10.0.0.0/16)                       │   │
                           │  │                                                          │   │
        Internet ──────────┼──┼────► Internet Gateway ────► Application Load Balancer   │   │
                           │  │                              (Public Subnets)            │   │
                           │  │   ┌──────────────────┐    ┌──────────────────┐          │   │
                           │  │   │ Public Subnet 1  │    │ Public Subnet 2  │          │   │
                           │  │   │  10.0.1.0/24     │    │  10.0.2.0/24     │          │   │
                           │  │   │     (AZ-1)       │    │     (AZ-2)       │          │   │
                           │  │   └────────┬─────────┘    └──────────────────┘          │   │
                           │  │            │                                             │   │
                           │  │       NAT Gateway                                        │   │
                           │  │            │                                             │   │
                           │  │   ┌────────▼─────────┐    ┌──────────────────┐          │   │
                           │  │   │ Private App      │    │ Private App      │          │   │
                           │  │   │ Subnet 1         │    │ Subnet 2         │          │   │
                           │  │   │ 10.0.3.0/24      │    │ 10.0.4.0/24      │          │   │
                           │  │   │ ┌──────────────┐ │    │ ┌──────────────┐ │          │   │
                           │  │   │ │  EC2 (ASG)   │ │    │ │  EC2 (ASG)   │ │          │   │
                           │  │   │ └──────────────┘ │    │ └──────────────┘ │          │   │
                           │  │   └────────┬─────────┘    └────────┬─────────┘          │   │
                           │  │            │                       │                     │   │
                           │  │   ┌────────▼─────────┐    ┌────────▼─────────┐          │   │
                           │  │   │ Private DB       │    │ Private DB       │          │   │
                           │  │   │ Subnet 1         │    │ Subnet 2         │          │   │
                           │  │   │ 10.0.5.0/24      │    │ 10.0.6.0/24      │          │   │
                           │  │   │ ┌──────────────┐ │    │ ┌──────────────┐ │          │   │
                           │  │   │ │ RDS Primary  │◄┼────┼►│ RDS Standby  │ │          │   │
                           │  │   │ │   (MySQL)    │ │    │ │  (Multi-AZ)  │ │          │   │
                           │  │   │ └──────────────┘ │    │ └──────────────┘ │          │   │
                           │  │   └──────────────────┘    └──────────────────┘          │   │
                           │  └─────────────────────────────────────────────────────────┘   │
                           └─────────────────────────────────────────────────────────────────┘
```

## Architecture Overview

| Layer          | Component       | Description                                               |
| -------------- | --------------- | --------------------------------------------------------- |
| **Networking** | VPC             | Custom VPC (10.0.0.0/16) with 6 subnets across 2 AZs      |
| **Web Tier**   | ALB             | Application Load Balancer distributing HTTP traffic       |
| **App Tier**   | ASG + EC2       | Auto Scaling Group with t3.micro instances running Apache |
| **Data Tier**  | RDS MySQL       | Multi-AZ MySQL 8.0 database with automatic failover       |
| **Security**   | Security Groups | Layered security with least-privilege access              |

## Key Features

| Feature               | Implementation            | Benefit                                      |
| --------------------- | ------------------------- | -------------------------------------------- |
| **Self-Healing**      | Auto Scaling Group        | Automatically replaces unhealthy instances   |
| **Fault Tolerance**   | Multi-AZ RDS              | Zero data loss during AZ failures            |
| **High Availability** | Multi-AZ deployment       | Survives single AZ outages                   |
| **Load Distribution** | Application Load Balancer | Even traffic distribution with health checks |
| **Network Isolation** | Private subnets           | Database has no public internet access       |
| **Outbound Access**   | NAT Gateway               | Private instances can reach the internet     |

## Tech Stack

- **Cloud Provider:** AWS
- **Infrastructure as Code:** Terraform (~> 5.0)
- **Region:** ap-southeast-1 (Singapore)
- **Database:** MySQL 8.0
- **Compute:** Amazon Linux 2023 + Apache HTTP Server

## Project Structure

```
Project-Resilience/
├── provider.tf      # AWS provider configuration
├── variables.tf     # Input variables (CIDR blocks, region)
├── network.tf       # VPC, subnets, gateways, route tables
├── security.tf      # Security groups for each tier
├── compute.tf       # ALB, ASG, Launch Template
├── database.tf      # RDS MySQL Multi-AZ instance
├── output.tf        # Output values (ALB DNS, DB endpoint)
└── README.md        # Project documentation
```

## Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) >= 1.0
- [AWS CLI](https://aws.amazon.com/cli/) configured with appropriate credentials
- AWS account with permissions for: VPC, EC2, RDS, ELB, Auto Scaling

## Deployment

### 1. Clone the repository

```bash
git clone <repository-url>
cd Project-Resilience
```

### 2. Initialize Terraform

```bash
terraform init
```

### 3. Review the execution plan

```bash
terraform plan
```

### 4. Deploy the infrastructure

```bash
terraform apply
```

### 5. Access your application

After deployment, Terraform will output the ALB DNS name. Access your application at:

```
http://<alb_dns_name>
```

## Outputs

| Output              | Description                                    |
| ------------------- | ---------------------------------------------- |
| `alb_dns_name`      | DNS name of the Application Load Balancer      |
| `database_endpoint` | Connection endpoint for the RDS MySQL database |

## Security Considerations

> **Important:** This project uses hardcoded database credentials for demonstration purposes.

For production deployments:

- Use [AWS Secrets Manager](https://aws.amazon.com/secrets-manager/) for database credentials
- Enable HTTPS on the ALB with an SSL certificate
- Consider adding AWS WAF for web application firewall protection
- Implement VPC Flow Logs for network monitoring
- Update the AMI ID in `compute.tf` to the latest Amazon Linux 2023

## Cost Optimization

This infrastructure uses cost-effective instance types suitable for development:

- **EC2:** t3.micro (ASG min: 2, max: 3)
- **RDS:** db.t3.micro with 20GB storage

Estimated monthly cost: ~$50-80 USD (varies by usage)

## Clean Up

To destroy all resources and avoid ongoing charges:

```bash
terraform destroy
```

## License

This project is for educational and demonstration purposes.
