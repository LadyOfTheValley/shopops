#!/bin/bash
set -euxo pipefail

# Update system and install utilities first
dnf update -y
dnf install -y git wget unzip

# Java 21
dnf install -y java-21-amazon-corretto

# Jenkins repository and installation
wget -O /etc/yum.repos.d/jenkins.repo \
  https://pkg.jenkins.io/redhat-stable/jenkins.repo

rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key
dnf install -y jenkins

# Docker
dnf install -y docker
systemctl enable --now docker
usermod -aG docker jenkins

# AWS CLI v2
curl -fL "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" \
  -o /tmp/awscliv2.zip

unzip -q /tmp/awscliv2.zip -d /tmp
/tmp/aws/install

# kubectl 1.33
curl -fL -o /usr/local/bin/kubectl \
  https://s3.us-west-2.amazonaws.com/amazon-eks/1.33.0/2025-05-01/bin/linux/amd64/kubectl

chmod +x /usr/local/bin/kubectl

# Trivy repository
cat <<'EOF' > /etc/yum.repos.d/trivy.repo
[trivy]
name=Trivy repository
baseurl=https://aquasecurity.github.io/trivy-repo/rpm/releases/$releasever/$basearch/
gpgcheck=1
enabled=1
gpgkey=https://aquasecurity.github.io/trivy-repo/rpm/public.key
EOF

dnf install -y trivy

# Start Jenkins after Docker is ready
systemctl enable --now jenkins
