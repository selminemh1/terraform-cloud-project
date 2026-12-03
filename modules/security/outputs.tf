output "alb_sg_id" {
  description = "Security Group de l'ALB."
  value       = aws_security_group.alb.id
}

output "app_sg_id" {
  description = "Security Group des instances."
  value       = aws_security_group.app.id
}

output "db_sg_id" {
  description = "Security Group de la base de donnees."
  value       = aws_security_group.db.id
}

output "instance_profile_name" {
  description = "Profil IAM a attacher aux instances EC2."
  value       = local.instance_profile_name
}