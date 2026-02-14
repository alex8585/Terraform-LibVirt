#cloud-config
hostname: ${hostname}
fqdn: ${hostname}.local

users:
  - name: alex
    sudo: ALL=(ALL) NOPASSWD:ALL
    groups: users, admin
    shell: /bin/bash
    lock_passwd: false
    passwd: "${password_hash}"
ssh_pwauth: true

