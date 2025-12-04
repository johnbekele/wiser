#!/bin/bash

# Docker Installation Script
# This script installs Docker CE and related packages on Ubuntu/Debian systems

set -e  # Exit on error

echo "Starting Docker installation..."

# Remove old versions if they exist
echo "Removing old Docker versions..."
sudo apt-get remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true

# Update package index
echo "Updating package index..."
sudo apt-get update -y

# Install prerequisites
echo "Installing prerequisites..."
sudo apt-get install -y \
    ca-certificates \
    curl \
    gnupg \
    lsb-release

# Add Docker's official GPG key
echo "Adding Docker's official GPG key..."
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

# Add Docker repository
echo "Adding Docker repository..."
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Update package index again
echo "Updating package index with Docker repository..."
sudo apt-get update -y

# Install Docker packages
echo "Installing Docker packages..."
sudo apt-get install -y \
    docker-ce \
    docker-ce-cli \
    containerd.io \
    docker-buildx-plugin \
    docker-compose-plugin

# Stop any existing Docker services properly
echo "Stopping existing Docker services..."
sudo systemctl stop docker.socket 2>/dev/null || true
sudo systemctl stop docker 2>/dev/null || true
sudo systemctl disable docker.socket 2>/dev/null || true

# Configure containerd
echo "Configuring containerd..."
sudo mkdir -p /etc/containerd
containerd config default | sudo tee /etc/containerd/config.toml > /dev/null

# Enable systemd cgroup driver in containerd (fixes common startup issues)
echo "Configuring containerd to use systemd cgroup driver..."
sudo sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml

# Restart containerd
echo "Restarting containerd..."
sudo systemctl restart containerd
sudo systemctl enable containerd

# Start and enable Docker service
echo "Starting Docker service..."
sudo systemctl daemon-reload
sudo systemctl enable docker
sudo systemctl start docker

# Check Docker service status
echo "Checking Docker service status..."
if sudo systemctl is-active --quiet docker; then
    echo "Docker service is running successfully."
else
    echo "Warning: Docker service failed to start. Checking status..."
    sudo systemctl status docker.service --no-pager -l || true
    echo "Checking logs..."
    sudo journalctl -xeu docker.service --no-pager -n 20 || true
    echo "Attempting to fix common issues..."
    
    # Try to fix cgroup driver issue
    sudo mkdir -p /etc/docker
    echo '{
  "exec-opts": ["native.cgroupdriver=systemd"],
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "100m"
  },
  "storage-driver": "overlay2"
}' | sudo tee /etc/docker/daemon.json > /dev/null
    
    sudo systemctl daemon-reload
    sudo systemctl restart docker
    
    if sudo systemctl is-active --quiet docker; then
        echo "Docker service started successfully after configuration fix."
    else
        echo "Error: Docker service still failed to start. Please check the logs above."
        exit 1
    fi
fi

# Add current user to docker group (optional, to run docker without sudo)
echo "Adding current user to docker group..."
sudo usermod -aG docker $USER

# Verify installation
echo "Verifying Docker installation..."
if sudo docker --version; then
    echo "Docker CLI is working."
else
    echo "Warning: Docker CLI verification failed."
fi

if sudo docker compose version; then
    echo "Docker Compose is working."
else
    echo "Warning: Docker Compose verification failed."
fi

# Test Docker daemon connectivity
echo "Testing Docker daemon connectivity..."
if sudo docker info > /dev/null 2>&1; then
    echo "Docker daemon is responding correctly."
else
    echo "Warning: Docker daemon is not responding. You may need to restart the service."
fi

echo ""
echo "Docker installation completed!"
echo "Note: You may need to log out and log back in for group changes to take effect."
echo "To check Docker service status, run: sudo systemctl status docker"

