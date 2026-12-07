#!/bin/bash
set -euo pipefail

# Script de inicializacao (User Data) para instancia AWS EC2 (Ubuntu ou Amazon Linux 2023)
# Instala e inicia o Docker para hospedar o container da one-page DermaPura Cosmeticos.

if command -v apt-get >/dev/null 2>&1; then
  apt-get update -y
  apt-get install -y docker.io curl
  systemctl enable docker
  systemctl start docker
  if id ubuntu >/dev/null 2>&1; then
    usermod -aG docker ubuntu
  fi
elif command -v dnf >/dev/null 2>&1; then
  dnf update -y
  dnf install -y docker curl
  systemctl enable docker
  systemctl start docker
  if id ec2-user >/dev/null 2>&1; then
    usermod -aG docker ec2-user
  fi
fi
