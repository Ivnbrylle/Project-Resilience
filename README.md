# Project Resilience: High-Availability 3-Tier AWS Stack

A production-grade, resilient infrastructure deployed on AWS using Terraform. This project demonstrates a decoupled 3-tier architecture designed to survive Availability Zone (AZ) failures.

## Architecture Overview
- **Networking:** Custom VPC with 6 subnets (2 Public, 2 Private App, 2 Private DB) across two Availability Zones in `ap-southeast-1`.
- **Compute:** Auto Scaling Group (ASG) maintaining web server fleet across multiple AZs.
- **Load Balancing:** Application Load Balancer (ALB) distributing traffic and performing health checks.
- **Database:** Amazon RDS MySQL instance with **Multi-AZ** enabled for synchronous data replication and automatic failover.
- **Security:** Layered Security Groups enforcing the Principle of Least Privilege.

## Key Features
- **Self-Healing:** ASG automatically replaces unhealthy instances.
- **Fault Tolerance:** Multi-AZ RDS ensures zero data loss during a data center outage.
- **Security:** Database is isolated in a private subnet with no public internet access.

## Tech Stack
- **Cloud:** AWS (EC2, VPC, RDS, ALB, ASG)
- **IaC:** Terraform
- **Region:** ap-southeast-1 (Singapore)