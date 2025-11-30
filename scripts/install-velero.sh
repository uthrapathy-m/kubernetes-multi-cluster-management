#!/bin/bash

# Velero Installation Script
# Author: Uthrapathy M

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

print_header() {
    echo -e "${BLUE}============================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}============================================${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${YELLOW}ℹ $1${NC}"
}

# Check AWS credentials
if [ -z "$AWS_ACCESS_KEY_ID" ] || [ -z "$AWS_SECRET_ACCESS_KEY" ]; then
    print_error "AWS credentials not set"
    echo "Please set AWS_ACCESS_KEY_ID and AWS_SECRET_ACCESS_KEY"
    exit 1
fi

# Variables
BUCKET_NAME="k8s-backup-velero-uthrapathy"
DR_BUCKET_NAME="k8s-backup-velero-uthrapathy-dr"
REGION="us-east-1"
DR_REGION="us-west-2"

# Create S3 buckets
print_header "Creating S3 Buckets for Backups"

aws s3 mb s3://$BUCKET_NAME --region $REGION || true
aws s3 mb s3://$DR_BUCKET_NAME --region $DR_REGION || true

print_success "S3 buckets created"

# Install Velero
print_header "Installing Velero"

velero install \
    --provider aws \
    --plugins velero/velero-plugin-for-aws:v1.8.0 \
    --bucket $BUCKET_NAME \
    --backup-location-config region=$REGION \
    --snapshot-location-config region=$REGION \
    --secret-file <(echo "[default]
aws_access_key_id=$AWS_ACCESS_KEY_ID
aws_secret_access_key=$AWS_SECRET_ACCESS_KEY")

# Wait for Velero to be ready
kubectl wait --for=condition=available --timeout=300s \
    deployment/velero -n velero

print_success "Velero installed"

# Configure backup schedules
print_header "Configuring Backup Schedules"

kubectl apply -f disaster-recovery/velero/backup-schedule.yaml

print_success "Backup schedules configured"

# Display information
print_header "Velero Configuration Complete"

echo "Backup bucket: s3://$BUCKET_NAME"
echo "DR bucket: s3://$DR_BUCKET_NAME"
echo ""
echo "Backup schedules:"
velero schedule get
echo ""
echo "To create a manual backup:"
echo "  ./disaster-recovery/scripts/backup.sh"
echo ""
echo "To restore from backup:"
echo "  ./disaster-recovery/scripts/restore.sh <backup-name>"

print_success "Velero installation complete!"