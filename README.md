# 🚀 AWS Infrastructure as Code: 2048 Game Deployment

This project automates the deployment of a highly available, containerized 2048 Game on AWS. It leverages Terraform for infrastructure provisioning, Ansible for configuration, and GitLab CI/CD for continuous deployment.

# 🏗 Architecture Overview

Cloud Provider
AWS (VPC, EC2, ALB, Route 53, NAT Gateway).

Networking
2 Public & 2 Private Subnets across eu-central-1a and eu-central-1b.

Security
Traffic is restricted via Security Groups; internal instances reside safely in private subnets.

Domain
Managed via Route 53 at tascademy.online.

# 🛠 Terraform Configuration

# Main.tf (Provider & Auth)
Defines the AWS provider in the eu-central-1 (Frankfurt) region. It generates a new RSA Key Pair for secure SSH access and stores the private key locally as a .pem file with read-only permissions.

# Network_infra_setup.tf (Networking)
Creates a VPC with a 10.0.0.0/16 CIDR block and provisions 2 Public and 2 Private Subnets across two Availability Zones. It also deploys an Internet Gateway and a NAT Gateway to manage traffic flow.

# Alb_setup.tf (Load Balancing)
Deploys an Application Load Balancer (ALB) across the public subnets. It configures a Target Group with health checks and sets up an HTTP Listener on Port 80 to forward traffic to the private EC2 instances.

# Security_setup.tf (Firewall)
Defines security rules where the ALB allows HTTP/S traffic from any source, while the EC2 instances only accept traffic from the ALB and SSH access from the Bastion Host.

# EC2_instances_setup.tf (Compute)
Provisions the Bastion Host (jump server) and two private Web Instances. It also automatically generates the Ansible inventory.ini file containing the necessary IP addresses for deployment.

# Route53.tf (DNS)
Sets up the Route 53 Hosted Zone for tascademy.online and creates an A-Record Alias pointing to the ALB. It outputs the Nameservers required for your domain registrar.

⚙️ Configuration & Deployment

1. Ansible Playbook (Playbook.yml)
Description
Handles the internal configuration of the private EC2 instances. It installs Docker and Nginx, builds the game container, and sets up Nginx as a Reverse Proxy to serve the application.

2. GitLab CI/CD (Gitlab_setup.yml)
Description
Integrates the Bastion Host for automated deployments. It installs dependencies like curl and jq, registers a GitLab Runner, and provides the scripts needed for the pipeline to trigger updates.

# 🔄 Deployment Flow

Step 1: Provisioning
Terraform builds the entire AWS network and compute resources from scratch.

Step 2: Initialization
Terraform triggers an initial Ansible playbook to prepare the software environment on the instances.

Step 3: Deployment
GitLab CI/CD utilizes the Bastion Host to deploy the 2048 Docker container to the private instances.

Step 4: Routing
Route 53 directs users to the ALB, which balances the live traffic across the game servers.
