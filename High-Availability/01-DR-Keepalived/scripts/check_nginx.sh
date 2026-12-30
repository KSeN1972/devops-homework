#!/bin/bash
# Скрипт проверки работоспособности Nginx
# Используется в Keepalived vrrp_script
# Возвращает 0 (успех) если всё работает, 1 (ошибка) если нет

# 1. Проверяем, слушается ли порт 80
ss -tlnp | grep -q ':80 ' || exit 1

# 2. Проверяем наличие index.html (проверяем оба возможных пути для CentOS и Debian/Kali)
if [ -f /usr/share/nginx/html/index.html ] || [ -f /var/www/html/index.html ]; then
    exit 0
else
    exit 1
fi
