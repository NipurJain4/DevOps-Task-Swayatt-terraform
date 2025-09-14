#!/bin/bash

# Update system
apt-get update -y

# Install Java 11
apt-get install -y openjdk-11-jdk

# Install Jenkins
wget -q -O - https://pkg.jenkins.io/debian-stable/jenkins.io.key | apt-key add -
sh -c 'echo deb https://pkg.jenkins.io/debian-stable binary/ > /etc/apt/sources.list.d/jenkins.list'
apt-get update -y
apt-get install -y jenkins

# Install Docker
apt-get install -y docker.io
systemctl start docker
systemctl enable docker
usermod -aG docker jenkins

# Install AWS CLI v2
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
./aws/install

# Install kubectl
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl

# Install Helm
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

# Start Jenkins
systemctl start jenkins
systemctl enable jenkins

# Configure AWS region
mkdir -p /var/lib/jenkins/.aws
echo "[default]" > /var/lib/jenkins/.aws/config
echo "region = ap-south-1" >> /var/lib/jenkins/.aws/config
chown -R jenkins:jenkins /var/lib/jenkins/.aws

# ECR Login helper
echo "aws ecr get-login-password --region ap-south-1 | docker login --username AWS --password-stdin ${ecr_uri}" > /usr/local/bin/ecr-login.sh
chmod +x /usr/local/bin/ecr-login.sh
