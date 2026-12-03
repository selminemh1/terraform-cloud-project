variable "name_prefix" {
  description = "Prefixe des noms (<projet>-<environnement>)."
  type        = string
}

variable "vpc_id" {
  description = "ID du VPC (sortie du module network)."
  type        = string
}

variable "app_port" {
  description = "Port HTTP des instances applicatives."
  type        = number
  default     = 80

  validation {
    condition     = var.app_port > 0 && var.app_port < 65536
    error_message = "app_port doit etre compris entre 1 et 65535."
  }
}

variable "db_port" {
  description = "Port de la base de donnees (PostgreSQL = 5432)."
  type        = number
  default     = 5432

  validation {
    condition     = var.db_port > 0 && var.db_port < 65536
    error_message = "db_port doit etre compris entre 1 et 65535."
  }
}

variable "create_iam_role" {
  description = "true = cree un role IAM moindre privilege (compte AWS normal). false = reutilise un profil existant (Learner Lab)."
  type        = bool
  default     = false
}

variable "existing_instance_profile_name" {
  description = "Profil d'instance existant utilise si create_iam_role = false."
  type        = string
  default     = "LabInstanceProfile"
}

variable "tags" {
  description = "Tags supplementaires."
  type        = map(string)
  default     = {}
}