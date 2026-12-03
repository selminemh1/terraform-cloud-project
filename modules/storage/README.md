# Module storage

Bucket S3 pour ressources, journaux et sauvegardes.

| Element | Configuration |
|---|---|
| Creation | terraform_data + AWS CLI (limite Learner Lab sur aws_s3_bucket) |
| Versioning | Active |
| Chiffrement | SSE-S3 (AES256) |
| Acces public | Bloque (4 options) |
| Politique | HTTPS obligatoire |
| Cycle de vie | Anciennes versions supprimees apres 30 j, logs/ apres 90 j, multipart abandonnes apres 7 j |

## Entrees
name_prefix, aws_region, noncurrent_days (30), log_expiration_days (90), tags.

## Sorties
bucket_name, bucket_arn.

## Prerequis
AWS CLI installee sur la machine qui execute Terraform (poste ou runner CI).