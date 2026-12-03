output "vpc_id" {
  description = "ID du VPC."
  value       = module.network.vpc_id
}

output "public_subnet_ids" {
  description = "Subnets publics."
  value       = module.network.public_subnet_ids
}

output "app_subnet_ids" {
  description = "Subnets applicatifs."
  value       = module.network.app_subnet_ids
}

output "db_subnet_ids" {
  description = "Subnets base de donnees."
  value       = module.network.db_subnet_ids
}

output "security_group_ids" {
  description = "Security Groups ALB / App / DB."
  value = {
    alb = module.security.alb_sg_id
    app = module.security.app_sg_id
    db  = module.security.db_sg_id
  }
}

output "instance_profile_name" {
  description = "Profil IAM des instances."
  value       = module.security.instance_profile_name
}
output "alb_url" {
  description = "URL publique de l'application."
  value       = "http://${module.load_balancer.alb_dns_name}"
}
output "asg_name" {
  description = "Nom de l'Auto Scaling Group."
  value       = module.compute.asg_name
}
output "db_address" {
  description = "Adresse privee de la base."
  value       = module.database.db_address
}

output "assets_bucket" {
  description = "Bucket de ressources."
  value       = module.storage.bucket_name
}