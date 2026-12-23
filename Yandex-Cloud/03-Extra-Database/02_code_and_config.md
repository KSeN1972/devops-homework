# Код и конфигурация

## 1. Добавление db-server в Terraform
В файл terraform/main.tf добавлен ресурс yandex_compute_instance.db-server:
- Платформа: standard-v3 (2 vCPU, 2 GB RAM, core_fraction=20)
- Прерываемая ВМ (preemptible = true)
- Диск: 5 ГБ HDD (network-hdd)
- Внутренний IP: 192.168.11.40, без публичного IP
- Пользователь ubuntu с SSH-ключом и паролем password123
- Security Group: private_sg (разрешает трафик только из внутренних подсетей)

В terraform/outputs.tf добавлен вывод IP:

    output "db_server_private_ip" {
      value = yandex_compute_instance.db_server.network_interface[0].ip_address
    }

## 2. Создание NAT-VM для доступа в интернет
Приватные машины (web-a, web-b, db-server) не имеют прямого доступа в интернет.
Создана виртуальная машина nat-vm с публичным IP, которая выступает шлюзом:
- Внутренний IP: 192.168.10.11
- Диск: 5 ГБ HDD
- Настроен iptables MASQUERADE для трансляции адресов
- Включена пересылка пакетов (net.ipv4.ip_forward=1)

Команды настройки NAT (выполняются через cloud-init):

    iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
    iptables -A FORWARD -i eth0 -o eth0 -m state --state RELATED,ESTABLISHED -j ACCEPT
    iptables -A FORWARD -i eth0 -o eth0 -j ACCEPT
    sysctl -p /etc/sysctl.d/99-nat.conf

## 3. Таблица маршрутизации
В Terraform добавлен ресурс yandex_vpc_route_table, который привязан к приватной подсети (yc-private-subnet).
Весь трафик с destination 0.0.0.0/0 направляется на next_hop_address 192.168.10.11 (nat-vm).

    resource "yandex_vpc_route_table" "nat_route" {
      name       = "nat-route"
      network_id = yandex_vpc_network.network.id
      static_route {
        destination_prefix = "0.0.0.0/0"
        next_hop_address   = "192.168.10.11"
      }
    }

## 4. Ansible inventory (playbooks/inventory.yml)
Инвентарь разделён на группы:
- web: web-a (192.168.11.20), web-b (192.168.11.30)
- db: db-server (192.168.11.40)

Подключение к приватным машинам идёт через бастион (настроено в ~/.ssh/config через ProxyJump).

## 5. Плейбуки Ansible
- install_postgresql.yml: обновляет кэш apt, устанавливает postgresql и postgresql-contrib, запускает и включает сервис. Работает через прозрачный NAT без прокси.
- check_services.yml: собирает service_facts и выводит статусы ssh, nginx (на web) и postgresql@12-main (на db). Используется default('not found') для безопасной обработки отсутствующих служб.
