# Задание 6: Интеграция кастомного Bash-скрипта (UserParameter)

## Цель задания
Научить Zabbix Agent выполнять пользовательский Bash-скрипт и передавать его результат на сервер.

## Выполненные действия
1. Создан исполняемый Bash-скрипт `/usr/local/bin/zabbix_custom.sh`, который принимает аргументы:
   - `1`: выводит ФИО ("Иванов С. Н.")
   - `2`: выводит текущую дату и время
2. В директорию агента (`/etc/zabbix/zabbix_agentd.conf.d/` и `/etc/zabbix/zabbix_agentd.d/` для совместимости) добавлен файл конфигурации с правилом:
   `UserParameter=my.custom.info[*],/usr/local/bin/zabbix_custom.sh $1`
3. Служба `zabbix-agent` перезапущена для применения настроек.
4. Работа проверена с Zabbix Server с помощью утилиты `zabbix_get`.

## Результат
Zabbix Server успешно опрашивает агент по ключу `my.custom.info[1]` и `my.custom.info[2]`, получая корректные текстовые значения.

## Скриншот
![Задание 6](screenshots/Zadanie_6.png)
