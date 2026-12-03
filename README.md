# terraform-cloud-project

[![terraform](https://github.com/selminemh1/terraform-cloud-project/actions/workflows/terraform.yml/badge.svg)](https://github.com/selminemh1/terraform-cloud-project/actions/workflows/terraform.yml)

Plateforme Cloud AWS **modulaire, sécurisée et reproductible** décrite avec Terraform, validée et déployée par un pipeline CI/CD GitHub Actions.
Projet « Terraform 5 : Infrastructure Cloud avec CI/CD » — parcours Cloud et Réseaux, EPI Digital School.

---

## Sommaire

1. [Architecture](#1-architecture)
2. [Prérequis](#2-prérequis)
3. [Authentification sans secret en clair](#3-authentification-sans-secret-en-clair)
4. [Mise en place du backend (une seule fois)](#4-mise-en-place-du-backend-une-seule-fois)
5. [Déploiement local : init, plan, apply, destroy](#5-déploiement-local--init-plan-apply-destroy)
6. [Modules](#6-modules)
7. [Variables et sorties principales](#7-variables-et-sorties-principales)
8. [Environnements](#8-environnements)
9. [Pipeline CI/CD](#9-pipeline-cicd)
10. [Procédure de démonstration (sans ligne de commande)](#10-procédure-de-démonstration-sans-ligne-de-commande)
11. [Coûts](#11-coûts)
12. [Limites connues](#12-limites-connues)
13. [Dépannage](#13-dépannage)

---

## 1. Architecture

![Architecture](docs/architecture.png)

```mermaid
flowchart TB
  U[Utilisateurs] -->|HTTP 80| IGW[Internet Gateway]
  subgraph VPC["VPC 10.20.0.0/16 (2 zones)"]
    IGW --> ALB[ALB - subnets publics]
    NAT[NAT Gateway - subnet public]
    ALB -->|80| EC2A[EC2 nginx us-east-1a]
    ALB -->|80| EC2B[EC2 nginx us-east-1b]
    EC2A & EC2B -->|5432| RDS[(RDS PostgreSQL - subnets DB)]
    EC2A & EC2B -.->|mises a jour| NAT
  end
  GH[GitHub Actions] -.->|terraform| VPC
  GH -.->|etat| S3S[(S3 backend d'etat)]
```

| Composant | Configuration |
|---|---|
| VPC | `10.20.0.0/16`, 2 zones (`us-east-1a`, `us-east-1b`) |
| Subnets publics | `10.20.1.0/24`, `10.20.2.0/24` → ALB, NAT |
| Subnets privés App | `10.20.11.0/24`, `10.20.12.0/24` → instances EC2 |
| Subnets privés DB | `10.20.21.0/24`, `10.20.22.0/24` → RDS (aucune route Internet) |
| Sortie contrôlée | NAT Gateway (1 en dev/test, 1 par zone en prod) |
| Calcul | Launch Template + Auto Scaling Group (min 2, max 4, cible CPU 50 %) |
| Base de données | RDS PostgreSQL 16, non publique, chiffrée, SSL obligatoire |
| Stockage | Bucket S3 privé, versionné, chiffré, cycle de vie |
| État Terraform | Bucket S3 distant, chiffré, versionné, verrou natif (`use_lockfile`) |

### Règles de sécurité

| Security Group | Entrée | Sortie |
|---|---|---|
| `alb-sg` | 80, 443 depuis `0.0.0.0/0` | 80 vers `app-sg` uniquement |
| `app-sg` | 80 depuis `alb-sg` uniquement | 80/443 (paquets via NAT), 5432 vers `db-sg` |
| `db-sg` | 5432 depuis `app-sg` uniquement | aucune |

Autres mesures : aucune clé SSH ni IP publique sur les instances (administration via SSM), IMDSv2 obligatoire, disques EBS chiffrés, buckets S3 avec blocage de l'accès public et HTTPS obligatoire, mot de passe RDS fourni uniquement par variable d'environnement.

### Organisation du dépôt

```
terraform-cloud-project/
├── .github/workflows/terraform.yml   # pipeline CI/CD
├── bootstrap/                        # securite du bucket d'etat
├── modules/
│   ├── network/        # VPC, subnets, IGW, NAT, routage
│   ├── security/       # Security Groups, IAM
│   ├── load-balancer/  # ALB, listeners, target group, health check
│   ├── compute/        # Launch Template, user_data, ASG, scaling
│   ├── database/       # RDS, subnet group, parametres
│   └── storage/        # S3, versioning, chiffrement, cycle de vie
├── environments/
│   ├── dev/  ├── test/  └── prod/   # memes modules, variables et etats separes
├── scripts/create-state-bucket.ps1
├── docs/
├── .gitignore  .gitattributes  README.md  LICENSE
```

---

## 2. Prérequis

| Outil | Version testée |
|---|---|
| Terraform | ≥ 1.10 (testé en 1.14.8) — requis pour `use_lockfile` |
| AWS CLI | v2 (utilisée aussi par le module `storage`) |
| Git | 2.x |
| Compte AWS | AWS Academy Learner Lab (région `us-east-1`) |
| Compte GitHub | dépôt avec GitHub Actions activé |

---

## 3. Authentification sans secret en clair

**Poste local** : copier les identifiants temporaires du Learner Lab (*AWS Details → AWS CLI → Show*) dans `~/.aws/credentials`, jamais dans le dépôt.

```ini
[default]
aws_access_key_id=...
aws_secret_access_key=...
aws_session_token=...
```

**Mot de passe RDS** : uniquement par variable d'environnement.

```powershell
$env:TF_VAR_db_password = "<mot-de-passe-de-12-caracteres-minimum>"
```

**Pipeline** : secrets GitHub (*Settings → Secrets and variables → Actions*) :
`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN`, `DB_PASSWORD`.

> Les identifiants du Learner Lab expirent à la fin de chaque session : mettre à jour les 3 secrets AWS avant toute exécution du pipeline.

Le `.gitignore` exclut `*.tfstate`, `.terraform/`, `*.tfvars` (sauf `*.tfvars.example`), `*.pem`, `*.key`, `.env`.

---

## 4. Mise en place du backend (une seule fois)

```powershell
# 1. Creer le bucket d'etat (AWS CLI, contournement de la limite Learner Lab)
powershell -ExecutionPolicy Bypass -File scripts\create-state-bucket.ps1

# 2. Appliquer la securite du bucket (versioning, chiffrement, acces public bloque, HTTPS)
cd bootstrap
terraform init
terraform apply
```

Chaque environnement utilise une clé distincte : `dev/terraform.tfstate`, `test/terraform.tfstate`, `prod/terraform.tfstate`.

---

## 5. Déploiement local : init, plan, apply, destroy

```powershell
cd environments\dev
$env:TF_VAR_db_password = "<mot-de-passe>"

terraform init
terraform fmt -check -recursive ..\..
terraform validate
terraform plan "-var-file=terraform.tfvars.example" -out=tfplan
terraform apply tfplan
terraform output alb_url

# Destruction de l'environnement apres la demonstration
terraform destroy "-var-file=terraform.tfvars.example"
```

> Sous PowerShell, l'option `-var-file=...` doit être placée entre guillemets.

---

## 6. Modules

| Module | Ressources | Sorties principales |
|---|---|---|
| `network` | VPC, 6 subnets, IGW, EIP, NAT, tables de routage | `vpc_id`, `public_subnet_ids`, `app_subnet_ids`, `db_subnet_ids` |
| `security` | 3 Security Groups + règles, rôle IAM optionnel | `alb_sg_id`, `app_sg_id`, `db_sg_id`, `instance_profile_name` |
| `load-balancer` | ALB, Target Group, listener HTTP (HTTPS si certificat) | `alb_dns_name`, `target_group_arn` |
| `compute` | Launch Template, ASG, politique CPU | `asg_name`, `launch_template_id` |
| `database` | Subnet group, parameter group, instance RDS | `db_address`, `db_port` |
| `storage` | Bucket S3 + versioning, chiffrement, politique, cycle de vie | `bucket_name`, `bucket_arn` |

Chaque module contient `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf` et un `README.md`.

---

## 7. Variables et sorties principales

| Variable | Exemple (dev) | Description |
|---|---|---|
| `aws_region` | `us-east-1` | Région (validation : us-east-1 / us-west-2) |
| `project_name` | `cloud5` | Préfixe de nommage |
| `environment` | `dev` | `dev`, `test` ou `prod` (validé) |
| `owner` | `selmine` | Tag `Owner` |
| `vpc_cidr` | `10.20.0.0/16` | Bloc réseau principal |
| `single_nat_gateway` | `true` | 1 NAT (dev/test) ou 1 par zone (prod) |
| `instance_type` | `t3.micro` | Type EC2 (liste autorisée) |
| `min_size` / `max_size` / `desired_capacity` | `2` / `4` / `2` | Dimensionnement ASG |
| `db_instance_class` | `db.t3.micro` | Classe RDS |
| `db_multi_az` | `false` | RDS Multi-AZ (true en prod) |
| `db_password` | *variable d'environnement* | Sensible, jamais dans un fichier |

Sorties : `alb_url`, `vpc_id`, `asg_name`, `db_address`, `assets_bucket`, `security_group_ids`.

Conventions : noms `<projet>-<environnement>-<ressource>`, tags `Project`, `Environment`, `Owner`, `ManagedBy` sur toutes les ressources, variables en `snake_case`.

---

## 8. Environnements

| | dev | test | prod |
|---|---|---|---|
| VPC | 10.20.0.0/16 | 10.30.0.0/16 | 10.40.0.0/16 |
| NAT | 1 | 1 | 1 par zone |
| EC2 | t3.micro, 2–4 | t3.micro, 2–3 | t3.small, 2–4 |
| RDS | db.t3.micro | db.t3.micro | db.t3.small Multi-AZ |
| Protection suppression / snapshot final | non | non | oui |
| Rétention sauvegardes | 1 j | 1 j | 7 j |
| Déploiement | automatique après merge | manuel + approbation | manuel + approbation, depuis `main` uniquement |

---

## 9. Pipeline CI/CD

Fichier : `.github/workflows/terraform.yml`

| Déclencheur | Jobs |
|---|---|
| Pull Request vers `main` | `fmt + validate` → `plan` (dev, test, prod) → plans publiés en artifacts |
| Push sur `main` (merge) | `fmt + validate` → `plan` ×3 → `apply (dev)` |
| Manuel (*Run workflow*) | `fmt + validate` → `plan`, `apply` ou `destroy` sur l'environnement choisi |

Contrôles :
- `main` protégée : Pull Request obligatoire, check `fmt + validate` obligatoire ;
- environnements GitHub `test` et `prod` avec approbation manuelle (*Required reviewers*) ;
- `prod` déployable uniquement depuis `main` ; `apply`/`destroy` refusés hors `main` ;
- secrets masqués dans les journaux, mot de passe marqué `sensitive`.

---

## 10. Procédure de démonstration (sans ligne de commande)

1. Learner Lab → **Start Lab** → attendre le voyant vert.
2. *AWS Details → AWS CLI → Show* → mettre à jour les 3 secrets AWS dans GitHub.
3. GitHub → **Actions → terraform → Run workflow** → branche `main`, environnement `dev`, action `apply` (≈ 10–15 min).
4. Ouvrir le job `apply (dev)` → récupérer `alb_url` dans les *Outputs* → ouvrir l'URL et actualiser (répartition entre les 2 zones).
5. Test de panne : console EC2 → arrêter une instance `cloud5-dev-app` → le site reste disponible, l'ASG la remplace.
6. Fin : **Run workflow** → `dev` / `destroy` → **End Lab**.

---

## 11. Coûts

Ressources payantes de l'environnement dev (tarifs à la demande us-east-1, indicatifs) :

| Ressource | Tarif | Remarque |
|---|---|---|
| NAT Gateway | ≈ 0,045 $/h + 0,045 $/Go | ressource la plus coûteuse |
| Application Load Balancer | ≈ 0,0225 $/h + LCU | |
| 2 × EC2 t3.micro | ≈ 0,0104 $/h chacune | |
| RDS db.t3.micro + 20 Go gp3 | ≈ 0,018 $/h + stockage | |
| Adresses IPv4 publiques (EIP NAT, ALB) | ≈ 0,005 $/h par adresse | |
| S3 (état + ressources) | quelques centimes / mois | |

Ordre de grandeur : **≈ 0,12 $/h**, soit ≈ 0,40 $ pour une séance de démonstration de 3 h, ou ≈ 90 $/mois si l'environnement restait allumé en continu.
Règle appliquée : **destruction de l'environnement après chaque séance** ; seul le bucket d'état est conservé.

---

## 12. Limites connues

| Limite | Cause | Adaptation |
|---|---|---|
| Rôles IAM non créés | Learner Lab interdit la création de rôles | `LabInstanceProfile` ; rôle moindre privilège disponible via `create_iam_role = true` |
| Pas d'OIDC GitHub → AWS | Learner Lab | Identifiants temporaires dans GitHub Secrets |
| `aws_s3_bucket` inutilisable | SCP refusant `s3:GetBucketObjectLockConfiguration` | Bucket créé par AWS CLI (`terraform_data` / script), sécurité gérée par Terraform |
| HTTP seulement | Pas de nom de domaine ni de certificat ACM | Listener HTTPS prêt (`certificate_arn`) |
| État du bootstrap local | Le bucket ne peut stocker son propre état avant d'exister | Configuration minimale, documentée |
| Identifiants expirant (~4 h) | Learner Lab | Mise à jour des secrets avant chaque exécution |

---

## 13. Dépannage

| Symptôme | Cause | Solution |
|---|---|---|
| `explicit deny in a service control policy` sur S3 | Restriction Learner Lab | Utiliser le script / module `storage` (création par CLI) |
| `Invalid security group description` | Apostrophe ou accent dans une description | Descriptions en ASCII simple |
| `AWSServiceRoleForAutoScaling` *access denied* | Rôle lié au service tout juste créé | Attendre 2 min, `terraform untaint` puis `plan`/`apply` |
| `Error parsing parameter '--tagging'` | Guillemets échappés dans `local-exec` sous Windows | Commande sans guillemets |
| `Too many command line arguments` | PowerShell coupe `-var-file=x.y` au point | `"-var-file=terraform.tfvars.example"` |
| `ExpiredToken` dans le pipeline | Session Learner Lab expirée | Mettre à jour les 3 secrets AWS |
| Plan non vide sur `rds.force_ssl` | `apply_method` différent | `apply_method = "pending-reboot"` |
| Ressource *tainted* après erreur | `apply` interrompu | Corriger puis relancer ; `terraform untaint` si la ressource est saine |

---

## Licence

MIT — voir [LICENSE](LICENSE).
