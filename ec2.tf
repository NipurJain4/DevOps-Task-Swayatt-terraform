# Get latest Ubuntu AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

# Security Group for Jenkins
resource "aws_security_group" "jenkins_sg" {
  name_prefix = "jenkins-sg"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "jenkins-security-group"
  }
}

# Jenkins EC2 Instance
resource "aws_instance" "jenkins_master" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.jenkins_instance_type
  key_name              = var.key_pair_name
  vpc_security_group_ids = [aws_security_group.jenkins_sg.id]
  subnet_id             = module.vpc.public_subnets[0]
  iam_instance_profile  = aws_iam_instance_profile.jenkins_profile.name

  user_data = base64encode(templatefile("${path.module}/jenkins-setup.sh", {
    ecr_uri = aws_ecr_repository.app_repo.repository_url
  }))

  tags = {
    Name = "jenkins-master"
  }
}

# Elastic IP for Jenkins
resource "aws_eip" "jenkins_eip" {
  instance = aws_instance.jenkins_master.id
  domain   = "vpc"

  tags = {
    Name = "jenkins-eip"
  }
}
