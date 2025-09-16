# ============================================================================
# HW03 - Сетевая инфраструктура с 3 подсетями
# ============================================================================

# VPC
resource "yandex_vpc_network" "hw03_network" {
  name        = "hw03-network"
  description = "Network for HW03 with 3 subnets"
}

# Subnet 1 - 10.1.0.0/24
resource "yandex_vpc_subnet" "subnet1" {
  name           = "subnet1"
  zone           = var.zone
  network_id     = yandex_vpc_network.hw03_network.id
  v4_cidr_blocks = ["10.1.0.0/24"]
}

# Subnet 2 - 10.2.0.0/24
resource "yandex_vpc_subnet" "subnet2" {
  name           = "subnet2"
  zone           = var.zone
  network_id     = yandex_vpc_network.hw03_network.id
  v4_cidr_blocks = ["10.2.0.0/24"]
}

# Subnet 3 - 10.3.0.0/24
resource "yandex_vpc_subnet" "subnet3" {
  name           = "subnet3"
  zone           = var.zone
  network_id     = yandex_vpc_network.hw08_network.id
  v4_cidr_blocks = ["10.3.0.0/24"]
}

# Security Group для VM1 - разрешает только трафик из subnet3
resource "yandex_vpc_security_group" "sg_vm1" {
  name       = "sg-vm1"
  network_id = yandex_vpc_network.hw03_network.id

  ingress {
    protocol       = "TCP"
    description    = "SSH from external"
    v4_cidr_blocks = [var.my_ip]
    port           = 22
  }

  ingress {
    protocol       = "ICMP"
    description    = "Allow ping ONLY from subnet3"
    v4_cidr_blocks = ["10.3.0.0/24"]
  }

  ingress {
    protocol       = "TCP"
    description    = "Allow TCP ONLY from subnet3"
    v4_cidr_blocks = ["10.3.0.0/24"]
    from_port      = 1
    to_port        = 65535
  }

  egress {
    protocol       = "ANY"
    description    = "Allow all outbound"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

# Security Group для VM2 - разрешает только трафик из subnet3
resource "yandex_vpc_security_group" "sg_vm2" {
  name       = "sg-vm2"
  network_id = yandex_vpc_network.hw03_network.id

  ingress {
    protocol       = "TCP"
    description    = "SSH from external"
    v4_cidr_blocks = [var.my_ip]
    port           = 22
  }

  ingress {
    protocol       = "ICMP"
    description    = "Allow ping ONLY from subnet3"
    v4_cidr_blocks = ["10.3.0.0/24"]
  }

  ingress {
    protocol       = "TCP"
    description    = "Allow TCP ONLY from subnet3"
    v4_cidr_blocks = ["10.3.0.0/24"]
    from_port      = 1
    to_port        = 65535
  }

  egress {
    protocol       = "ANY"
    description    = "Allow all outbound"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

# Security Group для VM3 - разрешает трафик ко всем
resource "yandex_vpc_security_group" "sg_vm3" {
  name       = "sg-vm3"
  network_id = yandex_vpc_network.hw03_network.id

  ingress {
    protocol       = "TCP"
    description    = "SSH"
    v4_cidr_blocks = [var.my_ip]
    port           = 22
  }

  ingress {
    protocol       = "ICMP"
    description    = "Allow ping from all subnets"
    v4_cidr_blocks = ["10.1.0.0/24", "10.2.0.0/24"]
  }

  ingress {
    protocol       = "TCP"
    description    = "Allow TCP from all subnets"
    v4_cidr_blocks = ["10.1.0.0/24", "10.2.0.0/24"]
    from_port      = 1
    to_port        = 65535
  }

  egress {
    protocol       = "ANY"
    description    = "Allow all outbound"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

# VM в subnet1
resource "yandex_compute_instance" "vm1" {
  name        = "hw03-vm1"
  hostname    = "vm1"
  zone        = var.zone
  platform_id = "standard-v1"

  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }

  scheduling_policy {
    preemptible = true
  }

  boot_disk {
    initialize_params {
      image_id = "fd8kdq6d0p8sij7h5qe3" # Ubuntu 20.04
      size     = 20
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.subnet1.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.sg_vm1.id]
  }

  metadata = {
    ssh-keys  = "ubuntu:${var.ssh_public_key}"
    user-data = "#cloud-config\nruncmd:\n  - echo 'VM1 in subnet1 ready' > /tmp/status"
  }
}

# VM в subnet2
resource "yandex_compute_instance" "vm2" {
  name        = "hw03-vm2"
  hostname    = "vm2"
  zone        = var.zone
  platform_id = "standard-v1"

  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }

  scheduling_policy {
    preemptible = true
  }

  boot_disk {
    initialize_params {
      image_id = "fd8kdq6d0p8sij7h5qe3" # Ubuntu 20.04
      size     = 20
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.subnet2.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.sg_vm2.id]
  }

  metadata = {
    ssh-keys  = "ubuntu:${var.ssh_public_key}"
    user-data = "#cloud-config\nruncmd:\n  - echo 'VM2 in subnet2 ready' > /tmp/status"
  }
}

# VM в subnet3
resource "yandex_compute_instance" "vm3" {
  name     = "hw03-vm3"
  hostname = "vm3"
  zone     = var.zone

  resources {
    cores  = 2
    memory = 2
  }

  boot_disk {
    initialize_params {
      image_id = "fd8kdq6d0p8sij7h5qe3" # Ubuntu 20.04
      size     = 20
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.subnet3.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.sg_vm3.id]
  }

  metadata = {
    ssh-keys  = "ubuntu:${var.ssh_public_key}"
    user-data = "#cloud-config\nruncmd:\n  - echo 'VM3 in subnet3 ready' > /tmp/status"
  }
}

# ============================================================================
# Outputs для HW03
# ============================================================================

output "hw03_vm_ips" {
  description = "IP адреса VM для тестирования"
  value = {
    vm1_external = yandex_compute_instance.vm1.network_interface.0.nat_ip_address
    vm1_internal = yandex_compute_instance.vm1.network_interface.0.ip_address
    vm2_external = yandex_compute_instance.vm2.network_interface.0.nat_ip_address
    vm2_internal = yandex_compute_instance.vm2.network_interface.0.ip_address
    vm3_external = yandex_compute_instance.vm3.network_interface.0.nat_ip_address
    vm3_internal = yandex_compute_instance.vm3.network_interface.0.ip_address
  }
}

output "hw03_test_instructions" {
  description = "Инструкции для тестирования сетевого взаимодействия"
  value       = <<-EOT
    
    ==================== HW03 - Тестирование сети ====================
    
    VM1 (subnet1): ${yandex_compute_instance.vm1.network_interface.0.ip_address} (${yandex_compute_instance.vm1.network_interface.0.nat_ip_address})
    VM2 (subnet2): ${yandex_compute_instance.vm2.network_interface.0.ip_address} (${yandex_compute_instance.vm2.network_interface.0.nat_ip_address})
    VM3 (subnet3): ${yandex_compute_instance.vm3.network_interface.0.ip_address} (${yandex_compute_instance.vm3.network_interface.0.nat_ip_address})
    
    ✅ Должно работать:
    1. VM3 → VM2: ssh ubuntu@${yandex_compute_instance.vm3.network_interface.0.nat_ip_address} "ping -c 3 ${yandex_compute_instance.vm2.network_interface.0.ip_address}"
    2. VM3 → VM1: ssh ubuntu@${yandex_compute_instance.vm3.network_interface.0.nat_ip_address} "ping -c 3 ${yandex_compute_instance.vm1.network_interface.0.ip_address}"
    
    ❌ НЕ должно работать:
    3. VM1 → VM2: ssh ubuntu@${yandex_compute_instance.vm1.network_interface.0.nat_ip_address} "ping -c 3 ${yandex_compute_instance.vm2.network_interface.0.ip_address}"
    
    Команды для быстрого тестирования:
    
    # Тест 1: VM3 → VM2 (должен работать)
    ssh ubuntu@${yandex_compute_instance.vm3.network_interface.0.nat_ip_address} "ping -c 3 ${yandex_compute_instance.vm2.network_interface.0.ip_address}"
    
    # Тест 2: VM3 → VM1 (должен работать)  
    ssh ubuntu@${yandex_compute_instance.vm3.network_interface.0.nat_ip_address} "ping -c 3 ${yandex_compute_instance.vm1.network_interface.0.ip_address}"
    
    # Тест 3: VM1 → VM2 (НЕ должен работать)
    ssh ubuntu@${yandex_compute_instance.vm1.network_interface.0.nat_ip_address} "ping -c 3 ${yandex_compute_instance.vm2.network_interface.0.ip_address}"
    
    ================================================================
    
  EOT
}
