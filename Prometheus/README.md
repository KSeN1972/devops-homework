# Домашнее задание: Prometheus Monitoring Stack

**Студент:** Сергей (KSeN1972)

---

# 🎯 Prometheus Monitoring Stack

Учебный проект по развёртыванию системы мониторинга инфраструктуры
на базе **Prometheus + Alertmanager + Grafana** с автоматизацией через **Ansible**.

## Что реализовано

- Мониторинг 13 Linux-серверов через `node_exporter`
- Мониторинг Windows-сервера через `windows_exporter`
- Мониторинг Docker через встроенные метрики демона
- Правило алертинга со статусами `PENDING` и `FIRING`
- Alertmanager как приёмник оповещений
- Дашборды Grafana (Node Exporter Full + Docker)
- Доступ к изолированной подсети `10.10.10.0/24` через bastion-host

## 🏗️ Архитектура инфраструктуры

### Серверы мониторинга
| Сервер | IP | Роль |
|--------|-----|------|
| Prometheus | 192.168.1.110 | Prometheus + Alertmanager + Grafana |

### Linux-серверы (node_exporter, порт 9100)
| Сервер | IP | Комментарий |
|--------|-----|-------------|
| docker-node1 | 192.168.1.100 | Docker-хост |
| ansible-control | 192.168.1.101 | Управляющий узел Ansible |
| auto-ct105 | 192.168.1.102 | LXC-контейнер |
| ubuntu-server | 192.168.1.103 | Ubuntu Server |
| bastion-host | 192.168.1.104 | Бастион (маршрутизация в 10.10.10.x) |
| jellyfin | 192.168.1.107 | Медиа-сервер |
| zabbix | 192.168.1.109 | Zabbix Server |
| zabbix7 | 192.168.1.111 | Zabbix Proxy |
| proxmox | 192.168.1.2 | Гипервизор Proxmox |
| web-a | 10.10.10.10 | Веб-сервер (за бастионом) |
| web-b | 10.10.10.11 | Веб-сервер (за бастионом) |

### Специализированные сервисы
| Сервер | IP | Порт | Комментарий |
|--------|-----|------|-------------|
| GitLab | 192.168.1.108 | 9101 | node_exporter на нестандартном порту |
| Windows | 192.168.1.200 | 9182 | windows_exporter |
| Docker | 192.168.1.100 | 9323 | Встроенные метрики Docker |

## ✅ Задание 1: Правило оповещения

**Задача:** Создать правило и поймать статус `PENDING`.

**Решение:**
1. Создан файл `/etc/prometheus/rules/node_down.yml`
2. В `prometheus.yml` добавлен блок `rule_files`
3. Остановлен `node_exporter` на сервере `jellyfin`
4. Пойман статус **PENDING** в Prometheus Alerts

![Задание 1](img/task1_pending.png)
## ✅ Задание 2: Установка Alertmanager

**Задача:** Установить Alertmanager и поймать статус `FIRING`.

**Решение:**
1. Скачан и установлен Alertmanager v0.27.0 с GitHub.
2. Настроен systemd-сервис и базовый конфиг.
3. В `prometheus.yml` добавлен блок `alerting` с таргетом `localhost:9093`.
4. Пойман красный статус **FIRING** в Prometheus и Alertmanager UI.

![FIRING](img/task2_firing.png) ![Alertmanager](img/task2_alertmanager.png)
## ✅ Задание 3: Мониторинг Docker

**Задача:** Активировать экспортёр метрик в Docker.

**Решение:**
1. Включены метрики в `/etc/docker/daemon.json`.
2. Docker слушает порт 9323.
3. Добавлена задача `docker` в `prometheus.yml`.
4. Таргет успешно перешёл в статус **UP**.

![Endpoint](img/task3_docker_endpoint.png) ![Target](img/task3_docker_target.png)
## ✅ Задание 4*: Дашборд в Grafana

**Задача:** Создать дашборд с метриками Docker и сервера.

**Решение:**
1. Установлена Grafana (порт 3000).
2. Добавлен Prometheus как источник данных.
3. Импортированы дашборды:
   - ID **1860** — Node Exporter Full
   - ID **17320** — Docker Host & Containers
4. Визуализация CPU, RAM, Disk, Network.

![Grafana](img/task4_grafana_dashboard.png)
## 🔧 Технические детали

**Версии:** Prometheus 2.45, Alertmanager 0.27, Grafana 10, Docker 29.10.

**Порты:**
- Prometheus: 9090 | Alertmanager: 9093 | Grafana: 3000
- Node Exporter: 9100 | Docker Metrics: 9323

**Сетевая маршрутизация:**
Для доступа к подсети `10.10.10.0/24` (web-a, web-b) на bastion-host включен IP-форвардинг:
`sysctl -w net.ipv4.ip_forward=1` и разрешен FORWARD в iptables.
## 🚀 Полезные команды и ссылки

**Проверка статусов:**
`ansible all -i /root/hosts.ini -m shell -a "systemctl is-active node_exporter"`

**Веб-интерфейсы:**
- Prometheus: http://192.168.1.110:9090
- Alertmanager: http://192.168.1.110:9093
- Grafana: http://192.168.1.110:3000 (admin/admin)

## 🎓 Выводы
Освоены Ansible, Prometheus, Alertmanager, Grafana, диагностика сетей.
Создан полноценный стек мониторинга уровня Junior/Middle DevOps.
