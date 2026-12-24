# Код и конфигурация

## 1. Изменения в Terraform (main.tf)
В файле `../01-Infrastructure/terraform/main.tf` была удалена строка:

    service_account_key_file = "./key.json"

Теперь провайдер Yandex Cloud не ищет файл ключа локально. Вместо этого он автоматически проверяет наличие переменной окружения `YC_TOKEN`.

## 2. Настройка Yandex Cloud CLI (yc)
Чтобы утилита `yc` могла генерировать токены, ей нужно указать путь к ключу сервисного аккаунта. Мы сделали это через команду:

    yc config set service-account-key /root/devops-homework/Yandex-Cloud/01-Infrastructure/terraform/key.json

## 3. Генерация IAM-токена
Токен генерируется командой:

    yc iam create-token

Он действителен в течение 12 часов. Мы сохраняем его в переменную окружения:

    export YC_TOKEN=$(yc iam create-token)

## 4. Автоматизация через ~/.bashrc
Чтобы не вводить команду экспорта вручную при каждом открытии терминала, мы добавили её в конец файла `~/.bashrc`:

    # Автоматическая генерация YC_TOKEN для Terraform
    export YC_TOKEN=$(yc iam create-token)

Теперь при каждом логине в систему токен будет обновляться автоматически.
