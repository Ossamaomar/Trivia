#!/bin/bash
# =============================================================
# EC2 Instance Setup Script (Ubuntu 22.04 / 24.04)
# Run this ONCE on a fresh EC2 instance to prepare it for deployment
#
# Usage:
#   ssh -i your-key.pem ubuntu@<ec2-ip>
#   curl -sSL https://raw.githubusercontent.com/<your-repo>/main/scripts/setup-ec2.sh | bash
#   OR copy this file and run: chmod +x setup-ec2.sh && ./setup-ec2.sh
# =============================================================

set -euo pipefail

echo "======================================"
echo "  EC2 Setup for TriviaApp"
echo "======================================"

# ---- Update system ----
echo "📦 Updating system packages..."
sudo apt-get update -y
sudo apt-get upgrade -y

# ---- Install Docker ----
echo "🐳 Installing Docker..."
sudo apt-get install -y ca-certificates curl gnupg lsb-release

sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt-get update -y
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Add current user to docker group (no sudo needed for docker commands)
sudo usermod -aG docker $USER

echo "✅ Docker installed: $(docker --version)"
echo "✅ Docker Compose installed: $(docker compose version)"

# ---- Install AWS CLI ----
echo "☁️  Installing AWS CLI..."
if ! command -v aws &> /dev/null; then
    curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
    sudo apt-get install -y unzip
    unzip -q awscliv2.zip
    sudo ./aws/install
    rm -rf aws awscliv2.zip
    echo "✅ AWS CLI installed: $(aws --version)"
else
    echo "✅ AWS CLI already installed: $(aws --version)"
fi

# ---- Create app directory ----
echo "📁 Creating application directory..."
mkdir -p ~/trivia-app

# ---- Copy docker-compose files ----
# These will be pulled from the repo during first deployment,
# but we create the directory structure now
echo "📄 Creating directory structure..."
mkdir -p ~/trivia-app/nginx

echo ""
echo "======================================"
echo "  ✅ Setup Complete!"
echo "======================================"
echo ""
echo "Next steps:"
echo ""
echo "1. Configure AWS CLI (for ECR access):"
echo "   aws configure"
echo "   - Enter your AWS Access Key ID"
echo "   - Enter your AWS Secret Access Key"
echo "   - Region: your AWS region (e.g., us-east-1)"
echo "   - Output format: json"
echo ""
echo "2. Copy docker-compose files to ~/trivia-app/:"
echo "   - docker-compose.yml"
echo "   - docker-compose.staging.yml (for staging server)"
echo "   - docker-compose.prod.yml (for production server)"
echo "   - nginx/nginx.conf"
echo ""
echo "3. Log out and log back in for Docker group to take effect:"
echo "   exit"
echo ""
echo "4. Test Docker works without sudo:"
echo "   docker run hello-world"
echo ""
