# Cree le bucket S3 du backend Terraform (s'il n'existe pas deja).
# Raison : dans AWS Academy Learner Lab, la ressource Terraform aws_s3_bucket
# echoue (lecture Object Lock interdite par la SCP). Toute la configuration
# de securite du bucket est ensuite geree par Terraform dans bootstrap/.

param(
  [string]$ProjectName = "cloud5",
  [string]$Region      = "us-east-1",
  [string]$Owner       = "selmine"
)

$Account = aws sts get-caller-identity --query Account --output text
$Bucket  = "$ProjectName-tfstate-$Account"

aws s3api head-bucket --bucket $Bucket 2>$null
if ($LASTEXITCODE -ne 0) {
  if ($Region -eq "us-east-1") {
    aws s3api create-bucket --bucket $Bucket --region $Region | Out-Null
  } else {
    aws s3api create-bucket --bucket $Bucket --region $Region --create-bucket-configuration LocationConstraint=$Region | Out-Null
  }
  Write-Host "Bucket cree : $Bucket"
} else {
  Write-Host "Bucket deja existant : $Bucket"
}

aws s3api put-bucket-tagging --bucket $Bucket --tagging "TagSet=[{Key=Project,Value=$ProjectName},{Key=Environment,Value=shared},{Key=ManagedBy,Value=Script},{Key=Owner,Value=$Owner}]"
Write-Host "Tags appliques."