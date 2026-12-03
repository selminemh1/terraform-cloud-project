# Module network

Cree un VPC sur plusieurs zones avec 3 niveaux de subnets :

| Niveau | Route par defaut | Usage |
|---|---|---|
| public | Internet Gateway | ALB, NAT |
| app | NAT Gateway | Instances EC2 |
| db | aucune | RDS |

## Entrees

| Nom | Type | Defaut | Description |
|---|---|---|---|
| name_prefix | string | - | Prefixe `<projet>-<env>` |
| vpc_cidr | string | - | CIDR du VPC |
| azs | list(string) | - | Zones (2 minimum) |
| public_subnet_cidrs | list(string) | - | Un CIDR par zone |
| app_subnet_cidrs | list(string) | - | Un CIDR par zone |
| db_subnet_cidrs | list(string) | - | Un CIDR par zone |
| single_nat_gateway | bool | true | 1 NAT (eco) ou 1 par zone (HA) |
| tags | map(string) | {} | Tags supplementaires |

## Sorties

`vpc_id`, `vpc_cidr`, `public_subnet_ids`, `app_subnet_ids`, `db_subnet_ids`, `nat_gateway_ids`

## Exemple

```hcl
module "network" {
  source              = "../../modules/network"
  name_prefix         = "cloud5-dev"
  vpc_cidr            = "10.20.0.0/16"
  azs                 = ["us-east-1a", "us-east-1b"]
  public_subnet_cidrs = ["10.20.1.0/24", "10.20.2.0/24"]
  app_subnet_cidrs    = ["10.20.11.0/24", "10.20.12.0/24"]
  db_subnet_cidrs     = ["10.20.21.0/24", "10.20.22.0/24"]
}
```