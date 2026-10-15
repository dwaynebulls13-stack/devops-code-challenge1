#!/bin/bash
set -euxo pipefail

dnf update -y
dnf install -y java-21-amazon-corretto-devel wget

wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key

dnf install -y jenkins

systemctl enable jenkins
systemctl start jenkins

dnf install -y docker

systemctl enable docker
systemctl start docker

usermod -aG docker jenkins

systemctl restart jenkins

dnf install -y git

dnf install -y unzip curl

if ! command -v aws >/dev/null 2>&1; then
    curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o /tmp/awscliv2.zip
    unzip -q /tmp/awscliv2.zip -d /tmp
    /tmp/aws/install
fi