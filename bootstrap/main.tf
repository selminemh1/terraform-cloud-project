# Identite du compte AWS : sert a construire le nom unique du bucket
data "aws_caller_identity" "current" {}

locals {
  # Le bucket est cree par scripts/create-state-bucket.ps1 (limite Learner Lab).
  # Terraform gere ici toute sa configuration de securite.
  bucket_name = "${var.project_name}-tfstate-${data.aws_caller_identity.current.account_id}"
  bucket_arn  = "arn:aws:s3:::${local.bucket_name}"

  common_tags = {
    Project     = var.project_name
    Environment = "shared"
    ManagedBy   = "Terraform"
    Owner       = var.owner
  }
}

# 1. Versioning : garde l'historique des etats
resource "aws_s3_bucket_versioning" "tfstate" {
  bucket = local.bucket_name

  versioning_configuration {
    status = "Enabled"
  }
}

# 2. Chiffrement cote serveur
resource "aws_s3_bucket_server_side_encryption_configuration" "tfstate" {
  bucket = local.bucket_name

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# 3. Blocage total de l'acces public
resource "aws_s3_bucket_public_access_block" "tfstate" {
  bucket = local.bucket_name

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# 4. Politique : refuser toute connexion non chiffree (HTTP)
data "aws_iam_policy_document" "tls_only" {
  statement {
    sid       = "DenyInsecureTransport"
    effect    = "Deny"
    actions   = ["s3:*"]
    resources = [local.bucket_arn, "${local.bucket_arn}/*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "tfstate" {
  bucket = local.bucket_name
  policy = data.aws_iam_policy_document.tls_only.json

  # Dependance explicite : AWS refuse parfois d'appliquer les deux en meme temps
  depends_on = [aws_s3_bucket_public_access_block.tfstate]
}