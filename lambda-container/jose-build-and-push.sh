#!/bin/bash

# Build and push Lambda container image to ECR
# Usage: ./build-and-push.sh <account-id> <region>

set -e

ACCOUNT_ID=$1
REGION=$2
REPO_NAME="rds-forensics"
IMAGE_TAG="latest"


export AWS_CONFIG_FILE=~/.aws-jforensic/config
export AWS_SHARED_CREDENTIALS_FILE=~/.aws-jforensic/credentials

aws sts get-caller-identity --query Account --output text

echo "does the above look correct (enter to continue ctrl-c to exit)"
read


if [ -z "$ACCOUNT_ID" ] || [ -z "$REGION" ]; then
    echo "Usage: ./build-and-push.sh <account-id> <region>"
    exit 1
fi

ECR_URI="${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com/${REPO_NAME}"

echo "Creating ECR repository if it doesn't exist..."
aws ecr describe-repositories --repository-names ${REPO_NAME} --region ${REGION} 2>/dev/null || \
    aws ecr create-repository --repository-name ${REPO_NAME} --region ${REGION}

echo "Logging in to ECR..."
aws ecr get-login-password --region ${REGION} | sudo docker login --username AWS --password-stdin ${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com

echo "Building Docker image..."
DOCKER_BUILDKIT=0 sudo docker build --no-cache --platform linux/amd64 -t ${REPO_NAME}:${IMAGE_TAG} .

echo "Tagging image..."
sudo docker tag ${REPO_NAME}:${IMAGE_TAG} ${ECR_URI}:${IMAGE_TAG}

echo "Pushing image to ECR..."
sudo docker push ${ECR_URI}:${IMAGE_TAG}

echo ""
echo "Converting OCI manifest to Docker v2 format..."
# Pull the manifest, convert it, and push back
aws ecr batch-get-image --repository-name ${REPO_NAME} --region ${REGION} \
    --image-ids imageTag=${IMAGE_TAG} \
    --accepted-media-types "application/vnd.docker.distribution.manifest.v2+json" \
    --query 'images[].imageManifest' --output text | \
aws ecr put-image --repository-name ${REPO_NAME} --region ${REGION} \
    --image-tag ${IMAGE_TAG} --image-manifest file:///dev/stdin || echo "Manifest conversion not needed or failed"

echo ""
echo "Verifying image manifest..."
aws ecr batch-get-image --repository-name ${REPO_NAME} --region ${REGION} --image-ids imageTag=${IMAGE_TAG} --accepted-media-types "application/vnd.docker.distribution.manifest.v2+json"

echo ""
echo "✅ Image pushed successfully!"
echo "Image URI: ${ECR_URI}:${IMAGE_TAG}"
echo ""
echo "Use this URI in your CloudFormation template's LambdaImageUri parameter"
