#!/bin/bash
# Скрипт проверки Load Average
# Используется в Keepalived vrrp_script для Задания 3
# Возвращает 0 (норма) если нагрузка низкая, 1 (проблема) если высокая

LA=$(cat /proc/loadavg | awk '{print $1}')
THRESHOLD=5.0  # Порог нагрузки

# Если нагрузка выше порога — выходим с кодом 1 (Keepalived снизит приоритет)
awk "BEGIN {if ($LA > $THRESHOLD) exit 1; else exit 0}"
