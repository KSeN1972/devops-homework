# Инструкции по запуску

## 1. Применение изменений в Terraform
Переходим в папку с Terraform и применяем изменения:
  cd ~/devops-homework/Yandex-Cloud/01-Infrastructure/terraform
  terraform apply -auto-approve

В выводе должен появиться IP db-server:
  db_server_private_ip = "192.168.10.40"

## 2. Настройка прокси на бастионе
Устанавливаем и настраиваем Squid:
  ssh bastion "sudo apt update && sudo apt install -y squid"
  ssh bastion "sudo sed -i 's/http_access deny all/http_access allow all/' /etc/squid/squid.conf"
  ssh bastion "sudo systemctl restart squid"

## 3. Настройка apt на приватных машинах
Для каждой приватной машины (web-a, web-b, db-server) выполняем:
  ssh <host> "echo 'Acquire::http::Proxy \"http://192.168.10.10:3128\";' | sudo tee /etc/apt/apt.conf.d/proxy.conf"
  ssh <host> "echo 'Acquire::https::Proxy \"http://192.168.10.10:3128\";' | sudo tee -a /etc/apt/apt.conf.d/proxy.conf"
  ssh <host> "echo 'Acquire::ForceIPv4 \"true\";' | sudo tee -a /etc/apt/apt.conf.d/proxy.conf"
  ssh <host> "sudo apt-get update"

## 4. Установка PostgreSQL через Ansible
Переходим в папку с плейбуками и запускаем установку:
  cd ~/devops-homework/Yandex-Cloud/03-Extra-Database/playbooks
  ansible-playbook -i inventory.yml install_postgresql.yml

## 5. Проверка состояния служб
Запускаем плейбук проверки:
  ansible-playbook -i inventory.yml check_services.yml

Ожидаемый результат:
- SSH на всех машинах: running
- Nginx на web-a и web-b: running
- PostgreSQL на db-server: running
