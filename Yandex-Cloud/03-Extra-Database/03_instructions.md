# Инструкции по запуску

## 1. Применение изменений в Terraform
Переходим в папку с Terraform и применяем изменения:

    cd ~/devops-homework/Yandex-Cloud/01-Infrastructure/terraform
    terraform apply -auto-approve

В выводе должны появиться IP-адреса всех машин:
- bastion_public_ip: публичный IP бастиона
- nat_vm_public_ip: публичный IP NAT-VM
- db_server_private_ip: 192.168.11.40

## 2. Обновление SSH-конфига
После применения Terraform обновляем SSH-конфигурацию для удобного подключения:

    ./update-ssh-config.sh

Этот скрипт автоматически добавит все машины в ~/.ssh/config с правильными IP-адресами и настройками ProxyJump через бастион.

## 3. Проверка подключения к машинам
Проверяем, что все машины доступны:

    ssh bastion "echo Bastion OK"
    ssh web-a "echo Web-A OK"
    ssh web-b "echo Web-B OK"
    ssh db-server "echo DB-Server OK"

## 4. Проверка NAT (доступ в интернет с приватных машин)
Приватные машины должны иметь доступ в интернет через NAT-VM:

    ssh db-server "ping -c 2 8.8.8.8"

Если пинг проходит — NAT настроен корректно.

## 5. Установка PostgreSQL через Ansible
Переходим в папку с плейбуками и запускаем установку:

    cd ~/devops-homework/Yandex-Cloud/03-Extra-Database/playbooks
    ansible-playbook -i inventory.yml install_postgresql.yml

Плейбук выполнит:
- Обновление кэша apt
- Установку postgresql и postgresql-contrib
- Запуск и включение сервиса PostgreSQL

Ожидаемый результат: `failed=0` в PLAY RECAP.

## 6. Проверка состояния служб
Запускаем плейбук проверки:

    ansible-playbook -i inventory.yml check_services.yml

Ожидаемый результат:
- SSH на всех машинах: running
- Nginx на web-a и web-b: running (если установлен)
- PostgreSQL на db-server: running

## 7. Полезные команды для проверки

Проверить версию PostgreSQL:

    ssh db-server "sudo -u postgres psql -c 'SELECT version();'"

Проверить, что PostgreSQL слушает порт 5432:

    ssh db-server "sudo ss -tlnp | grep 5432"

Проверить доступ в интернет с приватной машины:

    ssh web-a "curl -I https://google.com"

## 8. Устранение неполадок

Если apt-get update падает с ошибкой прокси:
- Проверить, что в плейбуке install_postgresql.yml нет блока `environment` с http_proxy
- Убедиться, что на машине нет файла /etc/apt/apt.conf.d/proxy.conf

Если NAT не работает:
- Проверить iptables на nat-vm: `ssh nat-vm "sudo iptables -t nat -L POSTROUTING -v -n"`
- Проверить ip_forward: `ssh nat-vm "cat /proc/sys/net/ipv4/ip_forward"` (должно быть 1)
