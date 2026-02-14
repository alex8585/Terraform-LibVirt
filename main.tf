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

# Базовый образ (один для всех VM)
resource "libvirt_volume" "ubuntu_image" {
  name   = "ubuntu24-base.qcow2"
  source = "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
  format = "qcow2"

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [source]
  }
}

# Создаем диск для каждой VM
resource "libvirt_volume" "ubuntu_disk" {
  for_each = var.vms

  name           = "${each.value.hostname}-disk.qcow2"
  base_volume_id = libvirt_volume.ubuntu_image.id
  size           = 20 * 1024 * 1024 * 1024
}

# Cloud-init для каждой VM
resource "libvirt_cloudinit_disk" "cloudinit" {
  for_each = var.vms

  name = "${each.value.hostname}-cloudinit.iso"

  user_data = templatefile("${path.module}/cloud-init.yaml.tpl", {
    hostname      = each.value.hostname
    password_hash = var.password_hash
  })

  network_config = templatefile("${path.module}/network-config.yaml.tpl", {
    ip_address = each.value.ip
  })
}

# Создаем VM для каждой записи
resource "libvirt_domain" "vm" {
  for_each = var.vms

  name   = each.value.hostname
  memory = each.value.memory
  vcpu   = each.value.vcpu

  disk {
    volume_id = libvirt_volume.ubuntu_disk[each.key].id
  }

  cloudinit = libvirt_cloudinit_disk.cloudinit[each.key].id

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

# Вывод информации о всех VM
output "vm_info" {
  value = {
    for k, v in var.vms : k => {
      hostname = v.hostname
      ip       = v.ip
      status   = "created"
    }
  }
}

