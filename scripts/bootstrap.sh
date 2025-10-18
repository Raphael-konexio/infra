#!/bin/bash
# Mode strict pour le script : arrête en cas d'erreur
set -euxo pipefail

echo ">>> [ETAPE 1/6] Mise à jour des paquets..."
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get upgrade -y
apt-get install -y curl wget git apt-transport-https ca-certificates software-properties-common

echo ">>> [ETAPE 2/6] Installation de Docker..."
# (Instructions officielles pour Docker sur Ubuntu)
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  tee /etc/apt/sources.list.d/docker.list > /dev/null
apt-get update
apt-get install -y docker-ce docker-ce-cli containerd.io

# Ajouter l'utilisateur 'vagrant' au groupe 'docker' pour ne pas utiliser 'sudo'
usermod -aG docker vagrant

echo ">>> [ETAPE 3/6] Installation de kubectl..."
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl

echo ">>> [ETAPE 4/6] Installation de k3d..."
# k3d est l'outil pour lancer K3s (un K8s léger) dans Docker [cite: 3, 9]
curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash

echo ">>> [ETAPE 5/6] Installation de ngrok (pour le 'tunnel')..."
curl -s https://ngrok-agent.s3.amazonaws.com/ngrok.asc | tee /etc/apt/trusted.gpg.d/ngrok.asc >/dev/null
echo "deb https://ngrok-agent.s3.amazonaws.com buster main" | tee /etc/apt/sources.list.d/ngrok.list
apt-get update
apt-get install -y ngrok

echo ">>> [ETAPE 6/6] Configuration des alias (confort)..."
# Ajoute des alias pratiques dans le .bashrc de l'utilisateur vagrant
echo "alias k='kubectl'" >> /home/vagrant/.bashrc
echo "source <(kubectl completion bash | sed 's/kubectl/k/g')" >> /home/vagrant/.bashrc

echo ">>> Provisioning terminé avec succès! <<<"