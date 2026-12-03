# Module compute

Launch Template + Auto Scaling Group + politique de scaling CPU.

| Element | Configuration |
|---|---|
| AMI | Amazon Linux 2023 la plus recente |
| user_data | Installe nginx, page avec hostname, instance ID et zone |
| Securite | Pas d'IP publique, pas de cle SSH, IMDSv2 obligatoire, disque chiffre |
| ASG | Subnets prives multi-AZ, health check ELB, instance refresh progressif |
| Scaling | Target tracking CPU moyen (50 % par defaut) |

## Entrees
name_prefix, environment, instance_type (t3.micro), app_subnet_ids, app_sg_id,
instance_profile_name, target_group_arn, min_size (2), max_size (4), desired_capacity (2), cpu_target (50), tags.

## Sorties
asg_name, launch_template_id, ami_id.