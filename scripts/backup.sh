#!/bin/bash

# Velero Backup Script
# Author: Uthrapathy M
# Purpose: Manual backup trigger for Kubernetes cluster

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
BACKUP_NAME="manual-backup-$(date +%Y%m%d-%H%M%S)"
NAMESPACES="production,staging,monitoring,argocd"

echo -e "${GREEN}Starting Kubernetes Backup...${NC}"
echo "Backup Name: $BACKUP_NAME"
echo "Namespaces: $NAMESPACES"

# Check if velero is installed
if ! command -v velero &> /dev/null; then
    echo -e "${RED}Velero CLI not found. Please install velero.${NC}"
    exit 1
fi

# Create backup
echo -e "${YELLOW}Creating backup...${NC}"
velero backup create $BACKUP_NAME \
    --include-namespaces $NAMESPACES \
    --snapshot-volumes \
    --default-volumes-to-restic \
    --wait

# Check backup status
echo -e "${YELLOW}Checking backup status...${NC}"
velero backup describe $BACKUP_NAME

# Get backup logs
echo -e "${YELLOW}Backup logs:${NC}"
velero backup logs $BACKUP_NAME

echo -e "${GREEN}Backup completed successfully!${NC}"
echo "Backup Name: $BACKUP_NAME"
echo ""
echo "To restore this backup, run:"
echo "  velero restore create --from-backup $BACKUP_NAME"