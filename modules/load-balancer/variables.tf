variable "name_prefix" {
  description = "Prefixe des noms (<projet>-<environnement>)."
  type        = string

  validation {
    condition     = length(var.name_prefix) <= 28
    error_message = "name_prefix : 28 caracteres maximum (nom d'ALB limite a 32)."
  }
}

variable "vpc_id" {
  description = "ID du VPC."
  type        = string
}

variable "public_subnet_ids" {
  description = "Subnets publics ou placer l'ALB (au moins 2 zones)."
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_ids) >= 2
    error_message = "L'ALB doit etre place dans au moins 2 subnets (2 zones)."
  }
}

variable "alb_sg_id" {
  description = "Security Group de l'ALB (sortie du module security)."
  type        = string
}

variable "app_port" {
  description = "Port HTTP des instances cibles."
  type        = number
  default     = 80
}

variable "health_check_path" {
  description = "Chemin teste par le health check."
  type        = string
  default     = "/"

  validation {
    condition     = startswith(var.health_check_path, "/")
    error_message = "health_check_path doit commencer par /."
  }
}

variable "certificate_arn" {
  description = "ARN d'un certificat ACM. Si renseigne : listener HTTPS + redirection HTTP->HTTPS."
  type        = string
  default     = null
}

variable "enable_deletion_protection" {
  description = "Protection contre la suppression de l'ALB (recommande en prod)."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags supplementaires."
  type        = map(string)
  default     = {}
}