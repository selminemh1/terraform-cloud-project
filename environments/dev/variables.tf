variable "aws_region" {
  description = "Region AWS (Learner Lab : us-east-1 ou us-west-2)."
  type        = string
  default     = "us-east-1"

  validation {
    condition     = contains(["us-east-1", "us-west-2"], var.aws_region)
    error_message = "Learner Lab : seules us-east-1 et us-west-2 sont autorisees."
  }
}

variable "project_name" {
  description = "Prefixe de nommage."
  type        = string
}

variable "environment" {
  description = "Nom de l'environnement."
  type        = string

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment doit valoir dev, test ou prod."
  }
}

variable "owner" {
  description = "Responsable des ressources (tag Owner)."
  type        = string
}

variable "vpc_cidr" {
  description = "Bloc reseau principal."
  type        = string
}

variable "azs" {
  description = "Zones de disponibilite."
  type        = list(string)
}

variable "public_subnet_cidrs" {
  description = "CIDR des subnets publics."
  type        = list(string)
}

variable "app_subnet_cidrs" {
  description = "CIDR des subnets applicatifs."
  type        = list(string)
}

variable "db_subnet_cidrs" {
  description = "CIDR des subnets base de donnees."
  type        = list(string)
}

variable "single_nat_gateway" {
  description = "Un seul NAT (true) ou un par zone (false)."
  type        = bool
  default     = true
}
variable "instance_type" {
  description = "Type d'instance EC2."
  type        = string
  default     = "t3.micro"
}

variable "min_size" {
  description = "Nombre minimal d'instances."
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Nombre maximal d'instances."
  type        = number
  default     = 4
}

variable "desired_capacity" {
  description = "Nombre d'instances souhaite."
  type        = number
  default     = 2
}
variable "db_password" {
  description = "Mot de passe RDS (via TF_VAR_db_password, jamais dans un fichier)."
  type        = string
  sensitive   = true
}

variable "db_instance_class" {
  description = "Classe RDS."
  type        = string
  default     = "db.t3.micro"
}

variable "db_multi_az" {
  description = "RDS Multi-AZ."
  type        = bool
  default     = false
}