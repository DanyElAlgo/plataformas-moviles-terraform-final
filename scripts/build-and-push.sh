#!/usr/bin/env bash
# Build & push the Purchases and Inventory images to ECR.
# Requires: aws CLI (logged in), docker. The ECR repos must already exist
# (run `terraform apply -target=aws_ecr_repository.purchases -target=aws_ecr_repository.inventory` first).
#
# Usage:
#   AWS_REGION=us-east-1 IMAGE_TAG=latest NAME_PREFIX=erp ./build-and-push.sh
set -euo pipefail

REGION="${AWS_REGION:-us-east-1}"
TAG="${IMAGE_TAG:-latest}"
PREFIX="${NAME_PREFIX:-erp}"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)" # proyecto/
BACKEND="$ROOT/backend"

ACCOUNT="$(aws sts get-caller-identity --query Account --output text)"
REGISTRY="${ACCOUNT}.dkr.ecr.${REGION}.amazonaws.com"

aws ecr get-login-password --region "$REGION" \
  | docker login --username AWS --password-stdin "$REGISTRY"

build_push() {
  local name="$1" dockerfile="$2"
  local repo="${REGISTRY}/${PREFIX}-${name}"
  echo ">> building ${repo}:${TAG}"
  docker build -f "$BACKEND/$dockerfile" -t "${repo}:${TAG}" "$BACKEND"
  docker push "${repo}:${TAG}"
}

build_push purchases Purchases.API/Dockerfile
build_push inventory Inventory.API/Dockerfile

echo "Done. Pushed ${PREFIX}-purchases:${TAG} and ${PREFIX}-inventory:${TAG} to ${REGISTRY}"
echo "If the App Runner services already exist, trigger a redeploy:"
echo "  aws apprunner start-deployment --region ${REGION} --service-arn <arn>"
