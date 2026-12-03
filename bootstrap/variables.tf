variable "aws_region" {
  description = "Region AWS (Learner Lab : us-east-1 ou us-west-2 uniquement)."
  type        = string
  default     = "us-east-1"

  validation {
    condition     = contains(["us-east-1", "us-west-2"], var.aws_region)
    error_message = "Learner Lab : seules les regions us-east-1 et us-west-2 sont autorisees."
  }
}

variable "project_name" {
  description = "Prefixe de nommage des ressources."
  type        = string
  default     = "cloud5"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,20}$", var.project_name))
    error_message = "project_name : 3 a 20 caracteres, minuscules, chiffres ou tirets."
  }
}

variable "owner" {
  description = "Responsable des ressources (tag Owner)."
  type        = string
  default     = "selmine"
}