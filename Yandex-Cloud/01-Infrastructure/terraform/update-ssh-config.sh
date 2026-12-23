#!/bin/bash
set -e

cd "$(dirname "$0")"

# Получаем актуальный публичный IP бастиона из Terraform
BASTION_IP=$(terraform output -raw bastion_public_ip)
echo "Current bastion IP: $BASTION_IP"

# Обновляем ~/.ssh/config
cat << SSHCONFIG > ~/.ssh/config
Host bastion
    HostName $BASTION_IP
    User ubuntu
    IdentityFile ~/.ssh/id_rsa
    StrictHostKeyChecking no
    UserKnownHostsFile /dev/null

Host web-a
    HostName 192.168.11.20
    User ubuntu
    IdentityFile ~/.ssh/id_rsa
    ProxyJump bastion
    StrictHostKeyChecking no
    UserKnownHostsFile /dev/null

Host web-b
    HostName 192.168.11.30
    User ubuntu
    IdentityFile ~/.ssh/id_rsa
    ProxyJump bastion
    StrictHostKeyChecking no
    UserKnownHostsFile /dev/null

Host db-server
    HostName 192.168.11.40
    User ubuntu
    IdentityFile ~/.ssh/id_rsa
    ProxyJump bastion
    StrictHostKeyChecking no
    UserKnownHostsFile /dev/null
SSHCONFIG

chmod 600 ~/.ssh/config
echo "SSH config updated successfully!"
