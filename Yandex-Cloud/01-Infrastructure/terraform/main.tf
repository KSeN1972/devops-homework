terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.47.0"
    }
  }
}

provider "yandex" {
  service_account_key_file = "./key.json"
  cloud_id  = var.cloud_id
  folder_id = var.folder_id
  zone      = var.zone
}

resource "yandex_vpc_network" "network" {
  name = "yc-homework-network"
}

resource "yandex_vpc_subnet" "public" {
  name           = "yc-public-subnet"
  zone           = "ru-central1-a"
  network_id     = yandex_vpc_network.network.id
  v4_cidr_blocks = ["192.168.10.0/24"]
}

resource "yandex_vpc_subnet" "private" {
  name           = "yc-private-subnet"
  zone           = "ru-central1-a"
  network_id     = yandex_vpc_network.network.id
  v4_cidr_blocks = ["192.168.11.0/24"]
  route_table_id = yandex_vpc_route_table.nat_route.id
}

resource "yandex_vpc_route_table" "nat_route" {
  name       = "nat-route"
  network_id = yandex_vpc_network.network.id
  static_route {
    destination_prefix = "0.0.0.0/0"
    next_hop_address   = "192.168.10.11"
  }
}

resource "yandex_vpc_security_group" "public_sg" {
  name        = "public-sg"
  description = "Security group for bastion and NAT-VM"
  network_id  = yandex_vpc_network.network.id

  ingress {
    protocol       = "TCP"
    description    = "Allow SSH from internet"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 22
  }
  ingress {
    protocol       = "ANY"
    description    = "Allow all from internal networks"
    v4_cidr_blocks = ["192.168.10.0/24", "192.168.11.0/24"]
  }
  egress {
    protocol       = "ANY"
    description    = "Allow all outbound"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_vpc_security_group" "private_sg" {
  name        = "private-sg"
  description = "Security group for private workloads"
  network_id  = yandex_vpc_network.network.id

  ingress {
    protocol       = "ANY"
    description    = "Allow all from internal networks"
    v4_cidr_blocks = ["192.168.10.0/24", "192.168.11.0/24"]
  }
  egress {
    protocol       = "ANY"
    description    = "Allow all outbound"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

# Базовый cloud-config для всех машин (гарантирует пароль и ключи)
locals {
  base_user_data = <<-EOT
    #cloud-config
    users:
      - name: ubuntu
        sudo: ALL=(ALL) NOPASSWD:ALL
        shell: /bin/bash
        ssh_authorized_keys:
          - ${file(var.ssh_key_path)}
    chpasswd:
      list: |
        ubuntu:password123
      expire: false
    ssh_pwauth: true
    write_files:
      - path: /etc/ssh/sshd_config.d/99-enable-password-auth.conf
        content: |
          PasswordAuthentication yes
    runcmd:
      - systemctl restart sshd
  EOT

  nat_user_data = <<-EOT
    #cloud-config
    users:
      - name: ubuntu
        sudo: ALL=(ALL) NOPASSWD:ALL
        shell: /bin/bash
        ssh_authorized_keys:
          - ${file(var.ssh_key_path)}
    write_files:
      - path: /etc/sysctl.d/99-nat.conf
        content: |
          net.ipv4.ip_forward=1
      - path: /etc/rc.local
        permissions: '0755'
        content: |
          #!/bin/bash
          iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
          iptables -A FORWARD -i eth0 -o eth0 -m state --state RELATED,ESTABLISHED -j ACCEPT
          iptables -A FORWARD -i eth0 -o eth0 -j ACCEPT
          exit 0
      - path: /etc/ssh/sshd_config.d/99-enable-password-auth.conf
        content: |
          PasswordAuthentication yes
    runcmd:
      - sysctl -p /etc/sysctl.d/99-nat.conf
      - /etc/rc.local
      - systemctl restart sshd
  EOT
}

resource "yandex_compute_instance" "bastion" {
  name        = "bastion"
  platform_id = "standard-v3"
  zone        = "ru-central1-a"
  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }
  boot_disk {
    initialize_params {
      image_id = "fd8vmcue7aajpmeo39kk"
      size     = 5
      type     = "network-ssd"
    }
  }
  network_interface {
    subnet_id          = yandex_vpc_subnet.public.id
    nat                = true
    ip_address         = "192.168.10.10"
    security_group_ids = [yandex_vpc_security_group.public_sg.id]
  }
  scheduling_policy { preemptible = true }
  metadata = {
    user-data = local.base_user_data
  }
}

resource "yandex_compute_instance" "nat_vm" {
  name        = "nat-vm"
  platform_id = "standard-v3"
  zone        = "ru-central1-a"
  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }
  boot_disk {
    initialize_params {
      image_id = "fd8vmcue7aajpmeo39kk"
      size     = 5
    }
  }
  network_interface {
    subnet_id          = yandex_vpc_subnet.public.id
    nat                = true
    ip_address         = "192.168.10.11"
    security_group_ids = [yandex_vpc_security_group.public_sg.id]
  }
  scheduling_policy { preemptible = true }
  metadata = {
    user-data = local.nat_user_data
  }
}

resource "yandex_compute_instance" "web_a" {
  name        = "web-a"
  platform_id = "standard-v3"
  zone        = "ru-central1-a"
  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }
  boot_disk {
    initialize_params {
      image_id = "fd8vmcue7aajpmeo39kk"
      size     = 5
    }
  }
  network_interface {
    subnet_id          = yandex_vpc_subnet.private.id
    nat                = false
    ip_address         = "192.168.11.20"
    security_group_ids = [yandex_vpc_security_group.private_sg.id]
  }
  scheduling_policy { preemptible = true }
  metadata = {
    user-data = local.base_user_data
  }
}

resource "yandex_compute_instance" "web_b" {
  name        = "web-b"
  platform_id = "standard-v3"
  zone        = "ru-central1-a"
  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }
  boot_disk {
    initialize_params {
      image_id = "fd8vmcue7aajpmeo39kk"
      size     = 5
    }
  }
  network_interface {
    subnet_id          = yandex_vpc_subnet.private.id
    nat                = false
    ip_address         = "192.168.11.30"
    security_group_ids = [yandex_vpc_security_group.private_sg.id]
  }
  scheduling_policy { preemptible = true }
  metadata = {
    user-data = local.base_user_data
  }
}

resource "yandex_compute_instance" "db_server" {
  name        = "db-server"
  platform_id = "standard-v3"
  zone        = "ru-central1-a"
  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }
  boot_disk {
    initialize_params {
      image_id = "fd8vmcue7aajpmeo39kk"
      size     = 5
    }
  }
  network_interface {
    subnet_id          = yandex_vpc_subnet.private.id
    nat                = false
    ip_address         = "192.168.11.40"
    security_group_ids = [yandex_vpc_security_group.private_sg.id]
  }
  scheduling_policy { preemptible = true }
  metadata = {
    user-data = local.base_user_data
  }
}
