output "db_address" {
  description = "Nom DNS prive de la base."
  value       = aws_db_instance.this.address
}

output "db_port" {
  description = "Port de la base."
  value       = aws_db_instance.this.port
}

output "db_name" {
  description = "Nom de la base."
  value       = aws_db_instance.this.db_name
}