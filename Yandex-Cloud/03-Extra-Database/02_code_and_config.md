# Код и конфигурация

## 1. Добавление db-server в Terraform
В файл terraform/main.tf добавлен ресурс yandex_compute_instance.db-server:
- Платформа: standard-v3 (2 vCPU, 2 GB RAM)
- Прерываемая ВМ (preemptible = true)
- Внутренний IP: 192.168.10.40, без публичного IP
- Пользователь ubuntu с SSH-ключом

В terraform/outputs.tf добавлен вывод IP:
output "db_server_private_ip" {
  value = yandex_compute_instance.db-server.network_interface[0].ip_address
}

## 2. Настройка HTTP-прокси (Squid) на бастионе
Приватные машины не имеют прямого доступа в интернет. 
На бастионе установлен Squid, слушающий порт 3128.
Команды настройки:
  sudo apt install -y squid
  sudo sed -i 's/http_access deny all/http_access allow all/' /etc/squid/squid.conf
  sudo systemctl restart squid

## 3. Конфигурация apt для работы через прокси
На приватных машинах создан файл /etc/apt/apt.conf.d/proxy.conf:
  Acquire::http::Proxy "http://192.168.10.10:3128";
  Acquire::https::Proxy "http://192.168.10.10:3128";
  Acquire::ForceIPv4 "true";

## 4. Ansible inventory (playbooks/inventory.yml)
Инвентарь разделён на группы:
- web: web-a, web-b
- db: db-server
Подключение к приватным машинам идет через бастион (настроено в ~/.ssh/config).

## 5. Плейбуки Ansible
- install_postgresql.yml: обновляет кэш apt, ставит postgresql и postgresql-contrib, запускает сервис.
- check_services.yml: собирает service_facts и выводит статусы ssh, nginx (на web) и postgresql@12-main (на db).
Используется default('not found') для безопасной обработки отсутствующих служб.
