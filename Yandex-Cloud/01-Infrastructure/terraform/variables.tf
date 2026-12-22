# Токен Yandex Cloud (получается через: yc iam create-token)
#variable "yandex_cloud_token" {
 # description = "IAM token for Yandex Cloud"
 # type        = string
#}

# ID облака (получается через: yc config list)
variable "cloud_id" {
  description = "Yandex Cloud ID"
  type        = string
  default     = "b1g69k99f0aa610vuk6e" # Замени на свой ID
}

# ID каталога (folder) (получается через: yc config list)
variable "folder_id" {
  description = "Yandex Cloud Folder ID"
  type        = string
  default     = "b1gf1bb8apin4ant5fpr" # Замени на свой ID
}

# Зона доступности
variable "zone" {
  description = "Yandex Cloud availability zone"
  type        = string
  default     = "ru-central1-a"
}

# Путь к SSH-ключу
variable "ssh_key_path" {
  description = "Path to SSH public key"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}
