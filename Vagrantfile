# -*- mode: ruby -*-
# vi: set ft=ruby :

Vagrant.configure("2") do |config|
  # 1. Définition de la VM
  config.vm.box = "ubuntu/jammy64" # Ubuntu 22.04 LTS
  config.vm.hostname = "k3d-argocd-node"

  # 2. Configuration réseau
  # On expose le port 8888 (notre app) et 8080 (UI ArgoCD) sur notre machine hôte
  config.vm.network "forwarded_port", guest: 8888, host: 8888
  config.vm.network "forwarded_port", guest: 8080, host: 8080

  # IP privée pour un accès stable
  config.vm.network "private_network", ip: "192.168.56.10"

  # 3. Allocation des ressources (K8s est gourmand)
  config.vm.provider "virtualbox" do |vb|
    vb.memory = "4096" # 4Go de RAM
    vb.cpus = "2"      # 2 CPUs
  end

  # 4. Provisioning : lance notre script d'installation au premier 'vagrant up'
  config.vm.provision "shell", path: "scripts/bootstrap.sh"
end