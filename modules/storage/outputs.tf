output "bucket_name" {
  description = "Nom du bucket de ressources."
  value       = local.bucket
}

output "bucket_arn" {
  description = "ARN du bucket."
  value       = "arn:aws:s3:::${local.bucket}"
}