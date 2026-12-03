# Module load-balancer

Cree un Application Load Balancer public multi-AZ, un Target Group avec health check et les listeners.

| Element | Configuration |
|---|---|
| ALB | Public, subnets publics, SG dedie, en-tetes invalides rejetes |
| Target Group | HTTP, type instance, health check `/` -> 200 toutes les 15 s |
| Listener 80 | Forward vers le TG (ou redirection HTTPS si certificat) |
| Listener 443 | Cree seulement si `certificate_arn` est renseigne |

## Entrees
name_prefix, vpc_id, public_subnet_ids, alb_sg_id, app_port (80), health_check_path ("/"),
certificate_arn (null), enable_deletion_protection (false), tags.

## Sorties
alb_dns_name, alb_arn_suffix, target_group_arn, target_group_arn_suffix.

## Limite
HTTPS necessite un certificat ACM lie a un nom de domaine (non disponible dans AWS Academy Learner Lab).