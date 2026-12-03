# Module security

Cree 3 Security Groups chaines (ALB -> App -> DB) et fournit le profil IAM des instances.

| SG | Entree | Sortie |
|---|---|---|
| alb | 80/443 depuis 0.0.0.0/0 | app_port vers SG app |
| app | app_port depuis SG alb | 80/443 (NAT), db_port vers SG db |
| db | db_port depuis SG app | aucune |

Aucun port SSH : administration via SSM Session Manager.

## Entrees
name_prefix, vpc_id, app_port (80), db_port (5432), create_iam_role (false),
existing_instance_profile_name ("LabInstanceProfile"), tags.

## Sorties
alb_sg_id, app_sg_id, db_sg_id, instance_profile_name.

## IAM
- create_iam_role = true : role dedie avec la seule politique AmazonSSMManagedInstanceCore (moindre privilege).
- create_iam_role = false : AWS Academy Learner Lab interdit la creation de roles, on reutilise LabInstanceProfile.