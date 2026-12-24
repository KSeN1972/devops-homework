# Задание 4: Безопасная передача токена Yandex Cloud в Terraform

## Описание задачи
Настройка безопасной авторизации Terraform в Yandex Cloud без хранения секретных ключей в коде. Переход на использование переменной окружения `YC_TOKEN`.

## Документация
- [Описание задачи](01_description.md)
- [Код и конфигурация](02_code_and_config.md)
- [Инструкции по запуску](03_instructions.md)

## Решённые проблемы
1. Хранение секретов в коде: удалён параметр `service_account_key_file` из `main.tf`.
2. Автоматизация авторизации: настроена генерация IAM-токена через `yc` CLI и передача его в Terraform через переменную окружения.

## Структура проекта
    04-Extra-Terraform-Token/
    ├── README.md
    ├── 01_description.md
    ├── 02_code_and_config.md
    ├── 03_instructions.md
    └── screenshots/

*(Примечание: изменения в коде Terraform применяются к файлу ../01-Infrastructure/terraform/main.tf)*

## Ключевые компоненты
1. **Yandex Cloud CLI (yc)**: утилита для управления облаком и генерации IAM-токенов.
2. **Переменная окружения YC_TOKEN**: используется провайдером Yandex Cloud в Terraform для безопасной авторизации.
3. **~/.bashrc**: файл конфигурации оболочки, в который добавлена команда для автоматической генерации токена при входе в систему.

## Результаты
Terraform успешно авторизуется в Yandex Cloud и управляет инфраструктурой (`terraform plan` показывает `No changes`) без хранения файла `key.json` или токена прямо в коде.

## Краткая инструкция по запуску
1. Убедитесь, что yc CLI настроен и файл ключа сервисного аккаунта доступен:

        yc config set service-account-key /root/devops-homework/Yandex-Cloud/01-Infrastructure/terraform/key.json

2. Сгенерируйте токен и экспортируйте его (или просто перезайдите в терминал, если команда уже есть в ~/.bashrc):

        export YC_TOKEN=$(yc iam create-token)

3. Запустите Terraform в папке с инфраструктурой:

        cd ~/devops-homework/Yandex-Cloud/01-Infrastructure/terraform
        terraform plan
