#!/bin/bash

# Velero Restore Script
# Author: Uthrapathy M
# Purpose: Restore Kubernetes cluster from backup

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check if backup name is provided
if [ -z "$1" ]; then
    echo -e "${RED}Error: Backup name is required${NC}"
    echo "Usage: $0 <backup-name>"
    echo ""
    echo "Available backups:"
    velero backup get
    exit 1
fi

BACKUP_NAME=$1
RESTORE_NAME="restore-$(date +%Y%m%d-%H%M%S)"

echo -e "${GREEN}Starting Kubernetes Restore...${NC}"
echo "Backup Name: $BACKUP_NAME"
echo "Restore Name: $RESTORE_NAME"

# Check if velero is installed
if ! command -v velero &> /dev/null; then
    echo -e "${RED}Velero CLI not found. Please install velero.${NC}"
    exit 1
fi

# Verify backup exists
echo -e "${YELLOW}Verifying backup exists...${NC}"
if ! velero backup get $BACKUP_NAME &> /dev/null; then
    echo -e "${RED}Backup $BACKUP_NAME not found${NC}"
    exit 1
fi

# Create restore
echo -e "${YELLOW}Creating restore...${NC}"
velero restore create $RESTORE_NAME \
    --from-backup $BACKUP_NAME \
    --wait

# Check restore status
echo -e "${YELLOW}Checking restore status...${NC}"
velero restore describe $RESTORE_NAME

# Get restore logs
echo -e "${YELLOW}Restore logs:${NC}"
velero restore logs $RESTORE_NAME

echo -e "${GREEN}Restore completed!${NC}"
echo "Restore Name: $RESTORE_NAME"
echo ""
echo "Please verify your applications are running correctly."