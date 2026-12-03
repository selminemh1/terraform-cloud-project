data "aws_caller_identity" "current" {}

locals {
  bucket_name  = "${var.name_prefix}-assets-${data.aws_caller_identity.current.account_id}"
  location_arg = var.aws_region == "us-east-1" ? "" : " --create-bucket-configuration LocationConstraint=${var.aws_region}"
  tag_set      = join(",", [for k, v in var.tags : "{Key=${k},Value=${v}}"])
}

# Creation / suppression du bucket via AWS CLI.
# Raison : dans AWS Academy Learner Lab, la ressource aws_s3_bucket echoue
# (lecture Object Lock interdite par la SCP).
resource "terraform_data" "bucket" {
  input = {
    name         = local.bucket_name
    region       = var.aws_region
    location_arg = local.location_arg
    tag_set      = local.tag_set
  }

  provisioner "local-exec" {
    command = "aws s3api create-bucket --bucket ${self.input.name} --region ${self.input.region}${self.input.location_arg}"
  }

  provisioner "local-exec" {
    command = "aws s3api put-bucket-tagging --bucket ${self.input.name} --tagging TagSet=[${self.input.tag_set}]"
  }

  provisioner "local-exec" {
    when    = destroy
    command = "aws s3 rb s3://${self.input.name} --force"
  }
}

locals {
  bucket = terraform_data.bucket.output.name
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = local.bucket

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket = local.bucket

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket = local.bucket

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

data "aws_iam_policy_document" "tls_only" {
  statement {
    sid       = "DenyInsecureTransport"
    effect    = "Deny"
    actions   = ["s3:*"]
    resources = ["arn:aws:s3:::${local.bucket}", "arn:aws:s3:::${local.bucket}/*"]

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

resource "aws_s3_bucket_policy" "this" {
  bucket     = local.bucket
  policy     = data.aws_iam_policy_document.tls_only.json
  depends_on = [aws_s3_bucket_public_access_block.this]
}

# Cycle de vie : nettoyage automatique (maitrise des couts)
resource "aws_s3_bucket_lifecycle_configuration" "this" {
  bucket = local.bucket

  rule {
    id     = "noncurrent-cleanup"
    status = "Enabled"
    filter {}

    noncurrent_version_expiration {
      noncurrent_days = var.noncurrent_days
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

  rule {
    id     = "logs-expiration"
    status = "Enabled"

    filter {
      prefix = "logs/"
    }

    expiration {
      days = var.log_expiration_days
    }
  }

  depends_on = [aws_s3_bucket_versioning.this]
}