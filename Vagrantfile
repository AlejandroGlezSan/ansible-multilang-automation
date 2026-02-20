# -*- mode: ruby -*-
# vi: set ft=ruby :

Vagrant.configure("2") do |config|
  # -----------------------------
  # Máquina Linux (Ubuntu 22.04)
  # -----------------------------
  config.vm.define "linux" do |linux|
    linux.vm.box = "ubuntu/jammy64"
    linux.vm.hostname = "linux-test"
    linux.vm.network "private_network", ip: "192.168.56.10"

    linux.vm.provider "virtualbox" do |vb|
      vb.memory = "1024"
      vb.cpus = 1
      vb.name = "ansible-linux-test"
    end

    # Configurar clave SSH de Vagrant para acceso sin contraseña
    linux.ssh.insert_key = false
    linux.vm.provision "file", source: "~/.vagrant.d/insecure_private_key", destination: "/home/vagrant/.ssh/id_rsa"
    linux.vm.provision "shell", inline: <<-SHELL
      chmod 600 /home/vagrant/.ssh/id_rsa
      # Opcional: instalar python3 (ya viene por defecto en Ubuntu)
    SHELL
  end

  # -----------------------------
  # Máquina Windows (Server 2019)
  # -----------------------------
  config.vm.define "windows" do |windows|
    windows.vm.box = "gusztavvargadr/windows-server-2019-standard"
    windows.vm.hostname = "windows-test"
    windows.vm.network "private_network", ip: "192.168.56.20"
    windows.vm.boot_timeout = 600   # 10 minutos (el default es 300)
    windows.vm.provider "virtualbox" do |vb|
      vb.memory = "3072"
      vb.cpus = 2
      vb.name = "ansible-windows-test"
      vb.gui = false
    end

    # Configurar WinRM para que Ansible pueda conectarse
    windows.vm.communicator = "winrm"
    windows.winrm.username = "vagrant"
    windows.winrm.password = "vagrant"

    # Ejecutar script de configuración inicial
    windows.vm.provision "shell", path: "scripts/vagrant/configure-winrm.ps1"
  end
end