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

# 1. VPC Network
resource "yandex_vpc_network" "network" {
  name = "yc-homework-network"
}

# 2. Single subnet for all machines
resource "yandex_vpc_subnet" "subnet" {
  name           = "yc-homework-subnet"
  zone           = "ru-central1-a"
  network_id     = yandex_vpc_network.network.id
  v4_cidr_blocks = ["192.168.10.0/24"]
}

# 3. Security Group - allow all traffic
resource "yandex_vpc_security_group" "allow_all" {
  name        = "allow-all-sg"
  description = "Allow all traffic for homework"
  network_id  = yandex_vpc_network.network.id

  ingress {
    protocol       = "ANY"
    description    = "Allow all inbound"
    from_port      = 0
    to_port        = 65535
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    protocol       = "ANY"
    description    = "Allow all outbound"
    from_port      = 0
    to_port        = 65535
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

# 4. Bastion host (with public IP)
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
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.subnet.id
    nat                = true
    ip_address         = "192.168.10.10"
    security_group_ids = [yandex_vpc_security_group.allow_all.id]
  }

  scheduling_policy {
    preemptible = true
  }

  metadata = {
    user-data = <<-EOT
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
    EOT
  }
}

# 5. Web server A (no public IP)
resource "yandex_compute_instance" "web-a" {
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
    subnet_id          = yandex_vpc_subnet.subnet.id
    nat                = false
    ip_address         = "192.168.10.20"
    security_group_ids = [yandex_vpc_security_group.allow_all.id]
  }

  scheduling_policy {
    preemptible = true
  }

  metadata = {
    user-data = <<-EOT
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
    EOT
  }
}

# 6. Web server B (no public IP)
resource "yandex_compute_instance" "web-b" {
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
    subnet_id          = yandex_vpc_subnet.subnet.id
    nat                = false
    ip_address         = "192.168.10.30"
    security_group_ids = [yandex_vpc_security_group.allow_all.id]
  }

  scheduling_policy {
    preemptible = true
  }

  metadata = {
    user-data = <<-EOT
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
    EOT
  }
}

# 7. Database server (no public IP)
resource "yandex_compute_instance" "db-server" {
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
    subnet_id          = yandex_vpc_subnet.subnet.id
    nat                = false
    ip_address         = "192.168.10.40"
    security_group_ids = [yandex_vpc_security_group.allow_all.id]
  }

  scheduling_policy {
    preemptible = true
  }

  metadata = {
    user-data = <<-EOT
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
    EOT
  }
}
