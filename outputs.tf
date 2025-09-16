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
