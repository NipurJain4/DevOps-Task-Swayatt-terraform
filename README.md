# AWS Infrastructure for Swayatt DevOps Pipeline

Terraform scripts to set up the complete AWS infrastructure for my DevOps project. This creates everything you need - Jenkins server, EKS cluster, ECR repository, and all the networking.

## Why I Built This

The main project works fine with existing infrastructure, but I wanted to show how to create a production-ready setup from scratch. Plus, Infrastructure as Code is pretty much mandatory these days.

## What Gets Created

**Jenkins Master (EC2)**
- t3.medium instance with everything pre-installed
- Docker, AWS CLI, kubectl, Helm all ready to go
- Proper IAM roles so Jenkins can push to ECR and deploy to EKS
- Static IP so the URL doesn't change

**EKS Cluster**
- Managed Kubernetes cluster (because who wants to manage masters?)
- 2 worker nodes to start with
- Auto-scaling group so it can grow if needed
- Private subnets for security

**Networking**
- Custom VPC with public/private subnets
- NAT Gateway for outbound internet from private subnets
- Security groups that actually make sense
- All the route tables and internet gateways

**ECR Repository**
- Private Docker registry
- Image scanning enabled (catches vulnerabilities)
- Lifecycle policies to clean up old images

## Cost Breakdown (ap-south-1)

I calculated this based on current AWS pricing:

- **EKS Control Plane**: $73/month (fixed cost)
- **EC2 Jenkins (t3.medium)**: ~$30/month
- **Worker Nodes (2x t3.medium)**: ~$60/month  
- **NAT Gateway**: ~$45/month (biggest surprise!)
- **EBS Storage**: ~$10/month
- **ECR Storage**: ~$5/month for images

**Total**: Around $220-250/month

*Note: Use smaller instances or spot pricing to reduce costs for dev environments*

## Quick Start

### Prerequisites
```bash
# Install Terraform
wget https://releases.hashicorp.com/terraform/1.6.0/terraform_1.6.0_linux_amd64.zip
unzip terraform_1.6.0_linux_amd64.zip
sudo mv terraform /usr/local/bin/

# Configure AWS (you'll need programmatic access)
aws configure
```

### Deploy Everything
```bash
git clone https://github.com/NipurJain4/DevOps-Task-Swayatt-terraform.git
cd DevOps-Task-Swayatt-terraform

# Initialize Terraform
terraform init

# See what will be created
terraform plan

# Create everything (takes about 15-20 minutes)
terraform apply

# Get the Jenkins URL
terraform output jenkins_url
```

### Connect to EKS
```bash
# Configure kubectl
aws eks update-kubeconfig --region ap-south-1 --name swayatt-eks-cluster

# Check if it's working
kubectl get nodes
```

## What I Learned Building This

**VPC Design**: Getting the subnets right was trickier than expected. EKS needs specific tags on subnets to work properly.

**IAM Permissions**: Jenkins needs quite a few permissions to work with ECR and EKS. I created a custom policy instead of using overly broad ones.

**EKS Networking**: The worker nodes need internet access to pull images, but you want them in private subnets for security. NAT Gateway solves this but costs money.

**Terraform Modules**: Used the community VPC and EKS modules instead of writing everything from scratch. Much cleaner and well-tested.

## File Structure

```
├── provider.tf         # AWS provider configuration
├── variables.tf        # Input variables (region, instance types, etc.)
├── vpc.tf             # VPC, subnets, routing (uses module)
├── eks.tf             # EKS cluster and node groups (uses module)
├── ec2.tf             # Jenkins server with security groups
├── ecr.tf             # Container registry
├── iam.tf             # IAM roles and policies
├── outputs.tf         # Important values like URLs and commands
└── jenkins-setup.sh   # User data script for Jenkins installation
```

## Customization

Want to change something? Edit `variables.tf`:

```hcl
variable "jenkins_instance_type" {
  default = "t3.small"  # Use smaller instance for dev
}

variable "aws_region" {
  default = "us-west-2"  # Change region
}
```

## Cleanup

When you're done testing:
```bash
terraform destroy
```

This will delete everything and stop the billing. Make sure to backup any important data first!

## Security Notes

- Jenkins runs in a public subnet (needs internet access for webhooks)
- EKS worker nodes are in private subnets
- Security groups follow least-privilege principle
- IAM roles are scoped to minimum required permissions
- ECR repository is private by default

## Troubleshooting

**EKS nodes not joining**: Check the IAM roles and security groups. The worker nodes need specific permissions.

**Jenkins can't access ECR**: Make sure the IAM instance profile is attached and has the ECR policy.

**High costs**: The NAT Gateway is expensive. For dev environments, you could put everything in public subnets (less secure but cheaper).

## Future Improvements

- **Multi-AZ setup**: Currently everything is in one AZ for simplicity
- **Spot instances**: Could save 60-70% on worker node costs
- **Application Load Balancer**: For proper SSL termination
- **CloudWatch monitoring**: Better observability
- **Backup automation**: EBS snapshots and cluster backups

---

This infrastructure supports the main DevOps pipeline project. Once deployed, you can run the Jenkins pipeline and it will deploy to this EKS cluster automatically.
