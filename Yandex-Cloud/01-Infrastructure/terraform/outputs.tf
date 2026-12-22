# Выводим внешний IP бастиона
output "bastion_public_ip" {
  description = "Public IP address of the bastion host"
  value       = yandex_compute_instance.bastion.network_interface[0].nat_ip_address
}

# Выводим внутренний IP веб-сервера A
output "web_a_private_ip" {
  description = "Private IP address of web server A"
  value       = yandex_compute_instance.web-a.network_interface[0].ip_address
}

# Выводим внутренний IP веб-сервера B
output "web_b_private_ip" {
  description = "Private IP address of web server B"
  value       = yandex_compute_instance.web-b.network_interface[0].ip_address
}

# Выводим внутренний IP сервера базы данных
output "db_server_private_ip" {
  description = "Private IP address of the database server"
  value       = yandex_compute_instance.db-server.network_interface[0].ip_address
}
