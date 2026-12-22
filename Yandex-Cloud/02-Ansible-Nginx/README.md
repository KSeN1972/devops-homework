# Задание 2: Автоматизация установки Nginx с помощью Ansible

## Цели задания
- Настроить управление конфигурациями с помощью Ansible.
- Автоматизировать установку и запуск веб-сервера Nginx на целевых хостах.
- Проверить работоспособность сервиса после автоматического развертывания.

## Используемые инструменты
- **Yandex Cloud** — облачная платформа для размещения виртуальных машин.
- **Ansible** — система управления конфигурациями и оркестрации.
- **Ubuntu 20.04/22.04** — операционная система на целевых серверах.

## Целевые хосты
В рамках задания используются два веб-сервера, созданных в Задании 1:
- `web-a` (внутренний IP: 192.168.10.20)
- `web-b` (внутренний IP: 192.168.10.30)

Управление осуществляется с узла `ansible-control` через SSH-туннель (ProxyJump) по бастион-хосту.
# Инфраструктура

## Виртуальные машины

В Yandex Cloud развернуты три виртуальные машины в зоне `ru-central1-a`:

| Имя | Назначение | Публичный IP | Внутренний IP |
|-----|------------|--------------|---------------|
| `bastion` | Бастион-хост (точка входа) | 89.169.158.207 | 192.168.10.10 |
| `web-a` | Веб-сервер | — | 192.168.10.20 |
| `web-b` | Веб-сервер | — | 192.168.10.30 |

**Почему у веб-серверов нет публичного IP?**
Это соответствует принципу "минимальных привилегий": прямой доступ из интернета есть только у бастиона. Веб-серверы доступны только из внутренней сети, что повышает безопасность.

![Виртуальные машины](screenshots/01_vm_list.png)

## Группа безопасности (Security Group)

Для всех машин используется единая группа безопасности allow-all-sg, которая разрешает весь входящий и исходящий трафик (для упрощения учебного стенда).

- Входящий: Any, порты 0-65535, от 0.0.0.0/0
- Исходящий: Any, порты 0-65535, на 0.0.0.0/0

![Security Group](screenshots/02_security_group.png)

## Схема подключения

ansible-control 
   |
   +-- (SSH) --> bastion (89.169.158.207)
                     |
                     +-- (SSH ProxyJump) --> web-a (192.168.10.20)
                     |
                     +-- (SSH ProxyJump) --> web-b (192.168.10.30)

Ansible подключается к веб-серверам через SSH-туннель, используя бастион как промежуточный узел.
# Файлы конфигурации Ansible

## 1. Инвентарь (inventory.yml)

Файл `playbooks/inventory.yml` описывает целевые хосты и параметры подключения к ним.

    all:
      children:
        web:
          hosts:
            web-a:
              ansible_host: 192.168.10.20
              ansible_user: ubuntu
              ansible_ssh_private_key_file: ~/.ssh/id_rsa
            web-b:
              ansible_host: 192.168.10.30
              ansible_user: ubuntu
              ansible_ssh_private_key_file: ~/.ssh/id_rsa

**Ключевые параметры:**
- `ansible_host`: внутренний IP-адрес машины в VPC.
- `ansible_user`: пользователь для SSH-подключения (ubuntu).
- `ansible_ssh_private_key_file`: путь к приватному SSH-ключу на узле управления.

## 2. Плейбук (install_nginx.yml)

Файл `playbooks/install_nginx.yml` содержит задачи для установки и запуска Nginx.

    ---
    - name: Install and start nginx on web servers
      hosts: web
      become: yes

      tasks:
        - name: Update apt package cache
          ansible.builtin.apt:
            update_cache: yes
            cache_valid_time: 3600

        - name: Install nginx package
          ansible.builtin.apt:
            name: nginx
            state: present

        - name: Start and enable nginx service
          ansible.builtin.service:
            name: nginx
            state: started
            enabled: true

        - name: Wait for nginx to listen on port 80
          ansible.builtin.wait_for:
            port: 80
            host: "{{ ansible_host }}"
            timeout: 15

**Описание задач:**
1. `Update apt package cache`: обновляет кэш пакетов apt (аналог `apt update`).
2. `Install nginx package`: устанавливает пакет `nginx` (аналог `apt install nginx`).
3. `Start and enable nginx service`: запускает сервис и добавляет его в автозагрузку.
4. `Wait for nginx to listen on port 80`: проверяет, что порт 80 открыт и Nginx готов принимать соединения.
# Результаты выполнения

## 1. Проверка подключения (Ping)

Перед запуском плейбука была выполнена проверка связи со всеми хостами группы web с помощью модуля ping.

Команда:
ansible all -i playbooks/inventory.yml -m ping

Результат: оба хоста (web-a и web-b) успешно ответили "pong". Это подтверждает, что SSH-туннели через бастион настроены корректно и Ansible имеет доступ к целевым серверам.

![Ansible Ping](screenshots/03_ansible_ping.png)

## 2. Запуск Playbook (Установка Nginx)

Был запущен плейбук для установки и настройки веб-сервера.

Команда:
ansible-playbook -i playbooks/inventory.yml playbooks/install_nginx.yml

Результат: все задачи выполнены успешно. В блоке PLAY RECAP видно, что для обоих хостов количество ошибок (failed) и недоступных хостов (unreachable) равно нулю.

![Playbook Run](screenshots/04_playbook_run.png)

## 3. Проверка работы Nginx

После установки была выполнена проверка HTTP-ответа от Nginx с помощью модуля uri.

Команда:
ansible web -i playbooks/inventory.yml -m uri -a "url=http://{{ ansible_host }} return_content=yes" -b

Результат: оба сервера вернули HTTP-статус 200 (OK) и стандартную приветственную страницу "Welcome to nginx!".

![Nginx Check](screenshots/05_nginx_check.png)
