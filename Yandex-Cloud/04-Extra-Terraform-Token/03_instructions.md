# Инструкции по запуску

## 1. Настройка Yandex Cloud CLI
Убедитесь, что утилита `yc` установлена и настроена. Если профиль ещё не создан, укажите путь к ключу сервисного аккаунта:

    yc config set service-account-key /root/devops-homework/Yandex-Cloud/01-Infrastructure/terraform/key.json

Проверьте конфигурацию:

    yc config list

## 2. Удаление ключа из кода Terraform
Откройте файл `../01-Infrastructure/terraform/main.tf` и удалите строку:

    service_account_key_file = "./key.json"

Теперь Terraform будет искать переменную окружения `YC_TOKEN` вместо файла ключа.

## 3. Генерация токена и запуск Terraform
Сгенерируйте токен и экспортируйте его в переменную окружения:

    export YC_TOKEN=$(yc iam create-token)

Теперь можно запускать Terraform. Он автоматически подхватит токен из окружения:

    cd ~/devops-homework/Yandex-Cloud/01-Infrastructure/terraform
    terraform plan

Если вы видите "No changes. Your infrastructure matches the configuration." — авторизация прошла успешно.

## 4. Автоматизация
Чтобы не вводить `export` каждый раз при открытии терминала, добавьте команду в конец файла `~/.bashrc`:

    echo 'export YC_TOKEN=$(yc iam create-token)' >> ~/.bashrc

Теперь при каждом новом входе в систему токен будет генерироваться автоматически (он живёт 12 часов, после чего обновится при следующем входе).
