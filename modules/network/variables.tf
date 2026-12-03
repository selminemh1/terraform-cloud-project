variable "name_prefix" {
  description = "Prefixe des noms (<projet>-<environnement>), ex : cloud5-dev."
  type        = string
}

variable "vpc_cidr" {
  description = "Bloc CIDR du VPC."
  type        = string

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr doit etre un bloc CIDR valide (ex : 10.20.0.0/16)."
  }
}

variable "azs" {
  description = "Zones de disponibilite utilisees (au moins 2)."
  type        = list(string)

  validation {
    condition     = length(var.azs) >= 2
    error_message = "Il faut au moins 2 zones de disponibilite."
  }
}

variable "public_subnet_cidrs" {
  description = "CIDR des subnets publics (ALB, NAT), un par zone."
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_cidrs) == length(var.azs)
    error_message = "Il faut exactement un subnet public par zone."
  }
}

variable "app_subnet_cidrs" {
  description = "CIDR des subnets prives applicatifs (EC2), un par zone."
  type        = list(string)

  validation {
    condition     = length(var.app_subnet_cidrs) == length(var.azs)
    error_message = "Il faut exactement un subnet applicatif par zone."
  }
}

variable "db_subnet_cidrs" {
  description = "CIDR des subnets prives base de donnees (RDS), un par zone."
  type        = list(string)

  validation {
    condition     = length(var.db_subnet_cidrs) == length(var.azs)
    error_message = "Il faut exactement un subnet DB par zone."
  }
}

variable "single_nat_gateway" {
  description = "true = un seul NAT (economique) ; false = un NAT par zone (haute disponibilite)."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags supplementaires appliques aux ressources du module."
  type        = map(string)
  default     = {}
}