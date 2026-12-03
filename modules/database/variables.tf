variable "name_prefix" {
  description = "Prefixe des noms (<projet>-<environnement>)."
  type        = string
}

variable "db_subnet_ids" {
  description = "Subnets prives DB (au moins 2 zones)."
  type        = list(string)

  validation {
    condition     = length(var.db_subnet_ids) >= 2
    error_message = "RDS exige des subnets dans au moins 2 zones."
  }
}

variable "db_sg_id" {
  description = "Security Group de la base."
  type        = string
}

variable "engine_version" {
  description = "Version majeure PostgreSQL."
  type        = string
  default     = "16"
}

variable "instance_class" {
  description = "Classe d'instance RDS."
  type        = string
  default     = "db.t3.micro"

  validation {
    condition     = contains(["db.t3.micro", "db.t3.small", "db.t4g.micro", "db.t4g.small"], var.instance_class)
    error_message = "Classe RDS non autorisee (Learner Lab / couts)."
  }
}

variable "allocated_storage" {
  description = "Stockage en Go."
  type        = number
  default     = 20

  validation {
    condition     = var.allocated_storage >= 20 && var.allocated_storage <= 100
    error_message = "allocated_storage doit etre entre 20 et 100 Go."
  }
}

variable "db_name" {
  description = "Nom de la base initiale."
  type        = string
  default     = "appdb"
}

variable "db_username" {
  description = "Utilisateur administrateur."
  type        = string
  default     = "appadmin"
}

variable "db_password" {
  description = "Mot de passe administrateur (fourni via TF_VAR_db_password, jamais dans Git)."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.db_password) >= 12
    error_message = "Le mot de passe doit contenir au moins 12 caracteres."
  }
}

variable "multi_az" {
  description = "Instance de secours dans une 2e zone (recommande en prod)."
  type        = bool
  default     = false
}

variable "backup_retention_period" {
  description = "Jours de conservation des sauvegardes automatiques."
  type        = number
  default     = 1

  validation {
    condition     = var.backup_retention_period >= 0 && var.backup_retention_period <= 35
    error_message = "Entre 0 et 35 jours."
  }
}

variable "deletion_protection" {
  description = "Protection contre la suppression (true en prod)."
  type        = bool
  default     = false
}

variable "skip_final_snapshot" {
  description = "Pas de snapshot final a la destruction (true en dev/test)."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags supplementaires."
  type        = map(string)
  default     = {}
}