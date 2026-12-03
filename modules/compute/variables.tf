variable "name_prefix" {
  description = "Prefixe des noms (<projet>-<environnement>)."
  type        = string
}

variable "instance_type" {
  description = "Type d'instance EC2."
  type        = string
  default     = "t3.micro"

  validation {
    condition     = contains(["t2.micro", "t3.micro", "t2.small", "t3.small", "t3.medium"], var.instance_type)
    error_message = "Type non autorise (Learner Lab / maitrise des couts)."
  }
}

variable "app_subnet_ids" {
  description = "Subnets prives applicatifs (au moins 2 zones)."
  type        = list(string)

  validation {
    condition     = length(var.app_subnet_ids) >= 2
    error_message = "Il faut au moins 2 subnets (2 zones)."
  }
}

variable "app_sg_id" {
  description = "Security Group des instances."
  type        = string
}

variable "instance_profile_name" {
  description = "Profil IAM attache aux instances."
  type        = string
}

variable "target_group_arn" {
  description = "Target Group de l'ALB."
  type        = string
}

variable "min_size" {
  description = "Nombre minimal d'instances."
  type        = number
  default     = 2

  validation {
    condition     = var.min_size >= 1
    error_message = "min_size doit etre >= 1."
  }
}

variable "max_size" {
  description = "Nombre maximal d'instances."
  type        = number
  default     = 4

  validation {
    condition     = var.max_size >= var.min_size
    error_message = "max_size doit etre >= min_size."
  }
}

variable "desired_capacity" {
  description = "Nombre d'instances souhaite."
  type        = number
  default     = 2

  validation {
    condition     = var.desired_capacity >= var.min_size && var.desired_capacity <= var.max_size
    error_message = "desired_capacity doit etre entre min_size et max_size."
  }
}

variable "cpu_target" {
  description = "CPU moyen cible (%) pour le scaling automatique."
  type        = number
  default     = 50
}

variable "environment" {
  description = "Nom de l'environnement (affiche sur la page)."
  type        = string
}

variable "tags" {
  description = "Tags appliques aux instances et volumes."
  type        = map(string)
  default     = {}
}