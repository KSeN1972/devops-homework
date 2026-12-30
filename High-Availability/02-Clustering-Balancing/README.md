# ⚖️ Кластеризация и балансировка нагрузки (HAProxy + Nginx)

В данном разделе выполнены задания по настройке балансировки нагрузки с использованием HAProxy и Nginx.

---

## Задание 1: Балансировка Round-robin на 4 уровне (L4)

### Что сделано
1. Запущены два простых Python-сервера на портах 8888 и 9999.
2. HAProxy настроен в режиме `mode tcp` (4 уровень).
3. Использован алгоритм балансировки `roundrobin`.

### Конфигурация HAProxy
Файл: `configs/task1_haproxy.cfg`
\`\`\`haproxy
frontend http_front
    bind *:80
    default_backend http_back

backend http_back
    balance roundrobin
    server srv1 127.0.0.1:8888 check
    server srv2 127.0.0.1:9999 check
\`\`\`

### Результаты тестирования
![Round-robin L4](screenshots/task1_roundrobin_test.png)
*Рис 1. Запросы равномерно распределяются между Server 1 и Server 2 по кругу.*

---
## Задание 2: Weighted Round Robin на 7 уровне (L7) с ACL

### Что сделано
1. Запущены три Python-сервера на портах 8001, 8002 и 8003.
2. HAProxy настроен в режиме `mode http` (7 уровень).
3. Настроено правило ACL: балансировка работает **только** для домена `example.local`.
4. Заданы веса серверов: 2, 3 и 4 соответственно.

### Конфигурация HAProxy
Файл: `configs/task2_haproxy.cfg`
\`\`\`haproxy
frontend http_front
    bind *:80
    acl is_example hdr(Host) -i example.local
    use_backend example_back if is_example
    default_backend error_back

backend example_back
    balance roundrobin
    server srv1 127.0.0.1:8001 weight 2 check
    server srv2 127.0.0.1:8002 weight 3 check
    server srv3 127.0.0.1:8003 weight 4 check

backend error_back
    http-request deny deny_status 403
\`\`\`

### Результаты тестирования
![ACL Deny](screenshots/task2_acl_deny.png)
*Рис 2. Запрос без правильного домена получает ошибку 403 Forbidden.*

![Weighted Round-robin](screenshots/task2_weighted_roundrobin.png)
*Рис 3. При 9 запросах к example.local распределение соответствует весам 2:3:4.*

---
## Задание 3: Связка Nginx + HAProxy (со звёздочкой)

### Что сделано
1. Nginx слушает порт 80.
2. Настроена раздача файлов `.jpg` напрямую из директории `/var/www/` силами Nginx.
3. Все остальные запросы Nginx проксирует (`proxy_pass`) в HAProxy на порт 8080.
4. HAProxy распределяет запросы между двумя Python-серверами (порты 8001 и 8002).

### Конфигурация Nginx
Файл: `configs/task3_nginx.conf`
\`\`\`nginx
server {
    listen 80 default_server;
    location ~ \.jpg$ {
        root /var/www;
    }
    location / {
        proxy_pass http://127.0.0.1:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
\`\`\`

### Результаты тестирования
![Nginx serves JPG](screenshots/task3_nginx_serves_jpg.png)
*Рис 4. Nginx самостоятельно отдаёт файл test.jpg (HTTP 200 OK).*

![HAProxy Round-robin](screenshots/task3_haproxy_roundrobin.png)
*Рис 5. Остальные запросы успешно проксируются через HAProxy к Python-серверам.*

---
## Задание 4: Виртуальные хосты (со звёздочкой)

### Что сделано
1. Запущены 4 Python-сервера (порты 8011, 8012 для example1.local и 8021, 8022 для example2.local).
2. В HAProxy настроены два отдельных бэкенда (`back1` и `back2`).
3. С помощью ACL трафик маршрутизируется в нужный бэкенд в зависимости от заголовка `Host`.

### Конфигурация HAProxy
Файл: `configs/task4_haproxy.cfg`
\`\`\`haproxy
frontend http_front
    bind *:8080
    acl is_site1 hdr(Host) -i example1.local
    acl is_site2 hdr(Host) -i example2.local
    use_backend back1 if is_site1
    use_backend back2 if is_site2

backend back1
    balance roundrobin
    server srv1 127.0.0.1:8011 check
    server srv2 127.0.0.1:8012 check

backend back2
    balance roundrobin
    server srv1 127.0.0.1:8021 check
    server srv2 127.0.0.1:8022 check
\`\`\`

### Результаты тестирования
![Example 1 Local](screenshots/task4_example1_local.png)
*Рис 6. Запросы к example1.local попадают в бэкенд back1.*

![Example 2 Local](screenshots/task4_example2_local.png)
*Рис 7. Запросы к example2.local попадают в бэкенд back2.*

---

## 📋 Используемые технологии

- **HAProxy** — балансировщик нагрузки
- **Nginx** — веб-сервер и обратный прокси
- **Python** — встроенный HTTP-сервер для тестов
- **CentOS 9** — операционная система
