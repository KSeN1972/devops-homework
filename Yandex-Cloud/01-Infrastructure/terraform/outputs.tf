output "bastion_public_ip" {
  description = "Public IP address of the bastion host"
  value       = yandex_compute_instance.bastion.network_interface[0].nat_ip_address
}

output "nat_vm_public_ip" {
  description = "Public IP address of the NAT-VM"
  value       = yandex_compute_instance.nat_vm.network_interface[0].nat_ip_address
}

output "web_a_private_ip" {
  description = "Private IP address of web server A"
  value       = yandex_compute_instance.web_a.network_interface[0].ip_address
}

output "web_b_private_ip" {
  description = "Private IP address of web server B"
  value       = yandex_compute_instance.web_b.network_interface[0].ip_address
}

output "db_server_private_ip" {
  description = "Private IP address of the database server"
  value       = yandex_compute_instance.db_server.network_interface[0].ip_address
}
