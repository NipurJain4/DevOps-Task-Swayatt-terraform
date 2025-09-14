# DevOps Task - Terraform Infrastructure

Infrastructure as Code for the Swayatt Logo Server DevOps pipeline using Terraform.

## 🏗️ Infrastructure Components

- **Jenkins Master**: EC2 instance with Docker, AWS CLI, kubectl, Helm
- **EKS Cluster**: Kubernetes cluster with 2 worker nodes
- **VPC**: Custom VPC with public/private subnets
- **ECR Repository**: Container registry for Docker images
- **IAM Roles**: Jenkins permissions for ECR/EKS access
- **Security Groups**: Network security configurations

## 🚀 Quick Start

### Prerequisites
```bash
# Install Terraform
curl -fsSL https://apt.releases.hashicorp.com/gpg | sudo apt-key add -
sudo apt-add-repository "deb [arch=amd64] https://apt.releases.hashicorp.com $(lsb_release -cs) main"
sudo apt-get update && sudo apt-get install terraform

# Configure AWS CLI
aws configure
```

### Deploy Infrastructure
```bash
# Clone repository
git clone https://github.com/NipurJain4/DevOps-Task-Swayatt-terraform.git
cd DevOps-Task-Swayatt-terraform

# Initialize Terraform
terraform init

# Plan deployment
terraform plan

# Apply infrastructure
terraform apply

# Configure kubectl
aws eks update-kubeconfig --region ap-south-1 --name swayatt-eks-cluster
```

## 📋 Resources Created

| Resource | Description |
|----------|-------------|
| EC2 Instance | Jenkins master with all tools |
| EKS Cluster | Managed Kubernetes cluster |
| VPC | Virtual Private Cloud with subnets |
| ECR Repository | Container image registry |
| IAM Roles | Jenkins ECR/EKS permissions |
| Security Groups | Network access controls |
| Elastic IP | Static IP for Jenkins |

## 🔗 Related Repositories

- **Main Application**: [DevOps-Task-Swayatt](https://github.com/NipurJain4/DevOps-Task-Swayatt.git)
- **Jenkins Shared Library**: [Jenkins_shared_liberary](https://github.com/NipurJain4/Jenkins_shared_liberary.git)
- **Helm Charts**: [DevOps-Task-Swayatt-helm_chart](https://github.com/NipurJain4/DevOps-Task-Swayatt-helm_chart.git)

## 💰 Cost Estimation

- EKS Cluster: ~$73/month
- EC2 Instances (t3.medium x2): ~$60/month
- NAT Gateway: ~$45/month
- **Total**: ~$178/month

## 🧹 Cleanup

```bash
terraform destroy
```

## 📝 Variables

| Variable | Default | Description |
|----------|---------|-------------|
| aws_region | ap-south-1 | AWS region |
| cluster_name | swayatt-eks-cluster | EKS cluster name |
| ecr_repo_name | sawattaya | ECR repository name |
