Infrastructure as Code: 2048 Game Deployment on AWS
This repository contains the Terraform and Ansible configuration files required to deploy a highly available infrastructure on AWS for the 2048 Game. The project automates the creation of a VPC, load balancing, private networking, and a CI/CD pipeline using GitLab.

Architecture Overview
Infrastructure: AWS (VPC, EC2, ALB, Route 53, NAT Gateway).

IaC: Terraform.

Configuration Management: Ansible.

Containerization: Docker.

CI/CD: GitLab Runner integration on a Bastion Host.

Domain: tascademy.online via Route 53.

Terraform Configuration Modules
The infrastructure is split into 6 modular Terraform files:

1. Main.tf
Defines the AWS provider in the eu-central-1 (Frankfurt) region.

Generates a new RSA Key Pair for secure SSH access.

Stores the private key locally as a .pem file with read-only permissions.

2. Network_infra_setup.tf
Creates a VPC with a 10.0.0.0/16 CIDR block.

Provisions 2 Public Subnets and 2 Private Subnets across two Availability Zones (eu-central-1a & eu-central-1b).

Deploys an Internet Gateway and a NAT Gateway (in the public subnet).

Configures Route Tables to ensure public subnets have direct internet access, while private subnets route traffic via the NAT Gateway.

3. Alb_setup.tf
Deploys an Application Load Balancer (ALB) across the public subnets.

Configures a Target Group with health checks to monitor instance status.

Sets up an HTTP Listener (Port 80) to forward traffic to the target group.

Registers the private EC2 instances to the load balancer.

4. Security_setup.tf
ALB Security Group: Allows inbound HTTP (80) and HTTPS (443) from anywhere.

EC2 Security Group:

Allows HTTP (80) traffic only from the ALB.

Allows SSH (22) from the Bastion Host.

Allows traffic on port 8080.

Bastion Security Group: Allows ICMP (Ping) and SSH (22) for remote management.

5. EC2_instances_setup.tf
Bastion Host (Public Subnet): Acts as a jump server. It comes pre-installed with Ansible, Docker, Git, and Nginx. It also hosts the deployment artifacts (Dockerfile, playbooks).

Web Instances (Private Subnets): Two EC2 instances running Nginx.

Inventory Automation: Automatically generates an Ansible inventory.ini containing the instance IPs.

6. Route53.tf
Sets up a Route 53 Hosted Zone for tascademy.online.

Creates an A-Record (Alias) pointing the domain to the ALB DNS name.

Outputs the Nameservers to be configured at the domain registrar (e.g., Hostinger).

Configuration & Deployment
Ansible Playbook (Playbook.yml)
The playbook handles the internal configuration of the private EC2 instances:

Installs and configures Docker and Nginx.

Builds and runs the 2048 Game container.

Configures Nginx as a Reverse Proxy to forward traffic to the container.

Performs a health check on the application endpoint.

GitLab CI/CD (Gitlab_setup.yml)
Configures the Bastion Host for automated deployments:

Installs dependencies (curl, jq).

Deploys and registers a GitLab Runner.

Provides scripts for the GitLab pipeline to trigger automated updates across the infrastructure.

Summary of Flow
Terraform builds the AWS network and compute resources.

Terraform triggers an initial Ansible playbook to prep the environment.

GitLab CI/CD uses the Bastion Host to run playbooks that deploy the 2048 Docker container on private instances.

Route 53 directs users to the ALB, which distributes traffic to the game servers
