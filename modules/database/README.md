# Module database

RDS PostgreSQL dans des subnets prives, accessible uniquement depuis le SG applicatif.

| Element | Configuration |
|---|---|
| Subnet group | Subnets DB prives (2 zones) |
| Parametres | rds.force_ssl = 1 (chiffrement en transit) |
| Instance | Non publique, stockage gp3 chiffre, sauvegardes automatiques |
| Secret | db_password marque sensitive, fourni via TF_VAR_db_password |

## Entrees
name_prefix, db_subnet_ids, db_sg_id, engine_version (16), instance_class (db.t3.micro),
allocated_storage (20), db_name, db_username, db_password (sensible), multi_az (false),
backup_retention_period (1), deletion_protection (false), skip_final_snapshot (true), tags.

## Sorties
db_address, db_port, db_name.