# Задание 3: Добавление сервера базы данных и проверка служб

## Описание задачи
Расширение инфраструктуры: добавлен db-server, настроен доступ в интернет для приватных машин через HTTP-прокси на бастионе, установлены и проверены службы (PostgreSQL и Nginx) через Ansible.

## Решённые проблемы
1. Отсутствие интернета у приватных машин: поднят Squid на бастионе (порт 3128), настроен apt на приватных машинах для работы через прокси с принудительным IPv4.
2. Установка PostgreSQL: успешно выполнена через Ansible с передачей переменных окружения прокси.
3. Проверка служб: написан плейбук, корректно проверяющий статусы SSH, Nginx и PostgreSQL.

## Структура проекта
03-Extra-Database/
|-- README.md
|-- 01_description.md
|-- 02_code_and_config.md
|-- 03_instructions.md
-- playbooks/
    |-- inventory.yml
    |-- install_postgresql.yml
    -- check_services.yml

## Ключевые компоненты
1. Terraform: добавлена ВМ db-server (192.168.10.40, без публичного IP, preemptible).
2. Прокси: Squid на бастионе, разрешающий весь трафик.
3. Apt config: файл /etc/apt/apt.conf.d/proxy.conf с настройками прокси и ForceIPv4.
4. Ansible: плейбуки для установки БД и проверки статусов служб.

## Результаты проверки служб
Все службы (SSH на всех, Nginx на web, PostgreSQL на db) имеют статус "running". Ошибок (failed=0) нет.

## Краткая инструкция по запуску
1. cd ~/devops-homework/Yandex-Cloud/01-Infrastructure/terraform && terraform apply -auto-approve
2. ssh bastion "sudo apt install -y squid && sudo sed -i 's/http_access deny all/http_access allow all/' /etc/squid/squid.conf && sudo systemctl restart squid"
3. Настроить proxy.conf на web-a, web-b, db-server (см. 03_instructions.md)
4. cd ~/devops-homework/Yandex-Cloud/03-Extra-Database/playbooks
5. ansible-playbook -i inventory.yml install_postgresql.yml
6. ansible-playbook -i inventory.yml check_services.yml
