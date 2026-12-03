output "state_bucket_name" {
  description = "Nom du bucket a utiliser dans les blocs backend."
  value       = local.bucket_name
}

output "state_bucket_arn" {
  description = "ARN du bucket d'etat."
  value       = local.bucket_arn
}

output "aws_region" {
  description = "Region du bucket d'etat."
  value       = var.aws_region
}