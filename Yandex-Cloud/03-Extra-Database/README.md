# Задание 3: Добавление сервера базы данных и проверка служб

## Описание задачи
Расширение инфраструктуры: добавлен db-server, настроен доступ в интернет для приватных машин через NAT-VM, установлены и проверены службы (PostgreSQL и Nginx) через Ansible.

## Документация
- [Описание задачи](01_description.md)
- [Код и конфигурация](02_code_and_config.md)
- [Инструкции по запуску](03_instructions.md)

## Решённые проблемы
1. Отсутствие интернета у приватных машин: создана NAT-VM (192.168.10.11) с настроенным iptables MASQUERADE, добавлена таблица маршрутизации для приватной подсети.
2. Установка PostgreSQL: успешно выполнена через Ansible с прозрачным доступом в интернет через NAT.
3. Проверка служб: написан плейбук, корректно проверяющий статусы SSH, Nginx и PostgreSQL.

## Структура проекта

    03-Extra-Database/
    ├── README.md
    ├── 01_description.md
    ├── 02_code_and_config.md
    ├── 03_instructions.md
    ├── playbooks/
    │   ├── inventory.yml
    │   ├── install_postgresql.yml
    │   └── check_services.yml
    └── screenshots/

## Ключевые компоненты
1. **Terraform**: добавлена ВМ db-server (192.168.11.40, без публичного IP, preemptible, HDD).
2. **NAT-VM**: виртуальная машина (192.168.10.11) с публичным IP, настроенная как шлюз для приватной подсети через iptables MASQUERADE.
3. **Таблица маршрутизации**: весь трафик из приватной подсети (192.168.11.0/24) направляется на NAT-VM.
4. **Ansible**: плейбуки для установки БД и проверки статусов служб.

## Результаты проверки служб
Все службы (SSH на всех, Nginx на web, PostgreSQL на db) имеют статус "running". Ошибок (failed=0) нет.

## Краткая инструкция по запуску

1. Развернуть инфраструктуру:

        cd ~/devops-homework/Yandex-Cloud/01-Infrastructure/terraform
        terraform apply -auto-approve
        ./update-ssh-config.sh

2. Установить PostgreSQL:

        cd ~/devops-homework/Yandex-Cloud/03-Extra-Database/playbooks
        ansible-playbook -i inventory.yml install_postgresql.yml

3. Проверить службы:

        ansible-playbook -i inventory.yml check_services.yml
