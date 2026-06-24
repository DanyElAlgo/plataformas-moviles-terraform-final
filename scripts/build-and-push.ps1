# Build & push the Purchases and Inventory images to ECR (Windows/PowerShell).
# Requires: aws CLI (logged in) and docker. The ECR repos must already exist
# (terraform apply "-target=aws_ecr_repository.purchases" "-target=aws_ecr_repository.inventory").
#
# Usage:
#   powershell -ExecutionPolicy Bypass -File infra/scripts/build-and-push.ps1
#   (override defaults: -Region us-east-1 -Tag latest -Prefix erp)
param(
  [string]$Region = $(if ($env:AWS_REGION) { $env:AWS_REGION } else { "us-east-1" }),
  [string]$Tag    = $(if ($env:IMAGE_TAG)  { $env:IMAGE_TAG }  else { "latest" }),
  [string]$Prefix = $(if ($env:NAME_PREFIX){ $env:NAME_PREFIX } else { "erp" })
)
$ErrorActionPreference = "Stop"

$root    = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path  # proyecto/
$backend = Join-Path $root "backend"

$account  = (aws sts get-caller-identity --query Account --output text).Trim()
$registry = "$account.dkr.ecr.$Region.amazonaws.com"

# ECR login. In Windows PowerShell 5.1, piping `aws ... | docker login --password-stdin`
# directly mangles the token (re-encoding/newline) -> "400 Bad Request". Running the
# pipe inside cmd.exe streams the bytes faithfully and keeps the token off the CLI args.
cmd /c "aws ecr get-login-password --region $Region | docker login --username AWS --password-stdin $registry"
if ($LASTEXITCODE -ne 0) { throw "ECR docker login failed (exit $LASTEXITCODE)" }

function Build-Push($name, $dockerfile) {
  $repo = "$registry/$Prefix-$name"
  Write-Host ">> building ${repo}:${Tag}"
  docker build -f (Join-Path $backend $dockerfile) -t "${repo}:${Tag}" $backend
  if ($LASTEXITCODE -ne 0) { throw "docker build failed for $name" }
  docker push "${repo}:${Tag}"
  if ($LASTEXITCODE -ne 0) { throw "docker push failed for $name" }
}

Build-Push "purchases" "Purchases.API/Dockerfile"
Build-Push "inventory" "Inventory.API/Dockerfile"

Write-Host "Done. Pushed $Prefix-purchases:$Tag and $Prefix-inventory:$Tag to $registry"
Write-Host "If the App Runner services already exist, trigger a redeploy:"
Write-Host "  aws apprunner start-deployment --region $Region --service-arn <arn>"
