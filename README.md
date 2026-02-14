# Terraform LibVirt Multi-VM Setup

A project for quick creation and management of multiple Ubuntu 24.04 virtual machines using Terraform and libvirt/KVM.

## 🎯 Features

- ✅ Create multiple VMs from a single configuration
- ✅ Static IP addresses for each VM
- ✅ Shared base image (saves disk space)
- ✅ Base image protected from deletion
- ✅ Easy addition of new VMs
- ✅ Cloud-init configuration

## 📁 Project Structure

```
teraform/
├── main.tf                    # Main Terraform configuration
├── variables.tf               # Variable definitions
├── terraform.tfvars           # Variable values (add VMs here)
├── cloud-init.yaml.tpl        # Cloud-init template
└── network-config.yaml.tpl    # Network configuration template
```

## 🔧 Requirements

- Arch Linux (or any Linux distribution)
- libvirt / KVM
- QEMU
- Terraform >= 1.0
- dmacvicar/libvirt provider

### Installing Dependencies (Arch Linux)

```bash
sudo pacman -S libvirt qemu virt-manager terraform dnsmasq
sudo systemctl enable --now libvirtd
sudo usermod -aG libvirt $USER
```

## 🚀 Quick Start

### 1. Clone the Repository

```bash
git clone <your-repo-url>
cd teraform
```

### 2. Configure VMs in terraform.tfvars

Edit `terraform.tfvars`:

```hcl
vms = {
  vm1 = {
    hostname = "vm1"
    ip       = "192.168.122.10"
    memory   = 2048
    vcpu     = 2
  }
  vm2 = {
    hostname = "vm2"
    ip       = "192.168.122.20"
    memory   = 2048
    vcpu     = 2
  }
  # Add more VMs as needed
}
```

### 3. Create VMs

```bash
terraform apply -auto-approve
```

### 4. Connect to VMs

```bash
ssh ubuntu@192.168.122.10  # vm1
ssh ubuntu@192.168.122.20  # vm2
```

**Username:** `ubuntu`  
**Password:** the one for which the hash was created in `variables.tf`

## 🗑️ Destroying VMs

### Proper command to destroy (preserves base image):

```bash
terraform destroy -target=libvirt_domain.vm -target=libvirt_volume.ubuntu_disk -target=libvirt_cloudinit_disk.cloudinit -auto-approve
```

### Destroy specific VM:

```bash
terraform destroy -target='libvirt_domain.vm["vm1"]' -auto-approve
```

### Complete destruction (including base image):

```bash
# First remove the protection
terraform state rm libvirt_volume.ubuntu_image

# Now destroy everything
terraform destroy -auto-approve
```

## 📝 VM Management

### Add a New VM

1. Edit `terraform.tfvars`:

```hcl
vms = {
  vm1 = { ... }
  vm2 = { ... }
  vm3 = {
    hostname = "vm3"
    ip       = "192.168.122.30"
    memory   = 4096
    vcpu     = 4
  }
}
```

2. Apply changes:

```bash
terraform apply -auto-approve
```

Terraform will create **only the new VM**, leaving existing ones untouched!

### Modify VM Parameters

After changing `terraform.tfvars`, run:

```bash
terraform apply -auto-approve
```

### List All VMs

```bash
sudo virsh list --all
```

### Connect to VM Console

```bash
sudo virsh console vm1
# Exit: Ctrl + ]
```

## 🔍 Verification

### View Created Files

```bash
ls -lh /var/lib/libvirt/images/
```

You will see:
- `ubuntu24-base.qcow2` - base image (600 MB, shared by all VMs)
- `vm1-disk.qcow2` - vm1 working disk
- `vm2-disk.qcow2` - vm2 working disk
- `vm1-cloudinit.iso` - vm1 configuration
- `vm2-cloudinit.iso` - vm2 configuration

### View VM IP Addresses

```bash
sudo virsh net-dhcp-leases default
# or
sudo virsh domifaddr vm1
```

### Check VM Status

```bash
sudo virsh list
terraform show
```

## 🛠️ Troubleshooting

### SSH: "WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED"

This is normal after recreating a VM. Remove the old key:

```bash
ssh-keygen -R 192.168.122.10
```

Or add to `~/.ssh/config`:

```
Host 192.168.122.*
    StrictHostKeyChecking no
    UserKnownHostsFile /dev/null
```

### VM Not Getting IP Address

Check libvirt network:

```bash
sudo virsh net-list
sudo virsh net-start default
```

### dnsmasq and libvirt Conflict

Edit `/etc/dnsmasq.conf`:

```
bind-interfaces
interface=wlp4s0
except-interface=virbr+
```

Restart:

```bash
sudo systemctl restart dnsmasq
```

## 📊 Default Specifications

- **OS:** Ubuntu 24.04 LTS (Noble Numbat)
- **Memory:** 2048 MB (configurable)
- **CPU:** 2 vCPU (configurable)
- **Disk:** 20 GB (configurable in main.tf)
- **Network:** 192.168.122.0/24 (libvirt default)
- **Gateway:** 192.168.122.1

## 🔐 Security

⚠️ **Important:** This project is designed for local test VMs. For production:

1. Use SSH keys instead of passwords
2. Change the default password
3. Configure a firewall
4. Use secure networks

### Using SSH Keys

Modify `cloud-init.yaml.tpl`:

```yaml
users:
  - name: ubuntu
    sudo: ALL=(ALL) NOPASSWD:ALL
    groups: users, admin
    shell: /bin/bash
    ssh_authorized_keys:
      - ssh-rsa AAAA... your-key-here
```

## 📚 Additional Resources

- [Terraform libvirt provider](https://registry.terraform.io/providers/dmacvicar/libvirt/latest/docs)
- [Cloud-init documentation](https://cloudinit.readthedocs.io/)
- [Ubuntu Cloud Images](https://cloud-images.ubuntu.com/)
- [libvirt documentation](https://libvirt.org/docs.html)

## 🤝 Contributing

Fork, improve, and create pull requests!

## 📄 License

MIT

## ✨ Author

Created with ❤️ to simplify KVM virtual machine management
