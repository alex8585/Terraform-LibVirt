terraform {
  required_providers {
    libvirt = {
      source  = "dmacvicar/libvirt"
      version = "0.7.6"
    }
  }
}

provider "libvirt" {
  uri = "qemu:///system"
}

# Базовый образ - НЕ ТРОГАТЬ при destroy
resource "libvirt_volume" "ubuntu_image" {
  name   = "ubuntu24-base.qcow2"
  source = "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
  format = "qcow2"
  
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [source]
  }
}

# Overlay диск - создается поверх базового образа
resource "libvirt_volume" "ubuntu_disk" {
  name           = "ubuntu24-disk.qcow2"
  base_volume_id = libvirt_volume.ubuntu_image.id  # ← ВАЖНО! Создает overlay
  size           = 20 * 1024 * 1024 * 1024
}

# Читаем cloud-init из файла
resource "libvirt_cloudinit_disk" "cloudinit" {
  name      = "cloudinit.iso"
  user_data = file("cloud-init.yaml")
  network_config = file("network-config.yaml")
}


# Создаем VM
resource "libvirt_domain" "ubuntu_vm" {
  name   = "ubuntu-vm"
  memory = 2048
  vcpu   = 2

  disk {
    volume_id = libvirt_volume.ubuntu_disk.id
  }

  cloudinit = libvirt_cloudinit_disk.cloudinit.id

  network_interface {
    network_name = "default"
  }

  console {
    type        = "pty"
    target_port = "0"
  }

  graphics {
    type = "spice"
  }
}

