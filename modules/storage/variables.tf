variable "name_prefix" {
  description = "Prefixe des noms (<projet>-<environnement>)."
  type        = string
}

variable "aws_region" {
  description = "Region du bucket."
  type        = string
}

variable "noncurrent_days" {
  description = "Jours avant suppression des anciennes versions d'objets."
  type        = number
  default     = 30
}

variable "log_expiration_days" {
  description = "Jours avant suppression des objets sous logs/."
  type        = number
  default     = 90
}

variable "tags" {
  description = "Tags appliques au bucket."
  type        = map(string)
  default     = {}
}