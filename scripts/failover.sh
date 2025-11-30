#!/bin/bash

# Disaster Recovery Failover Script
# Author: Uthrapathy M
# Purpose: Automated failover to DR cluster

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Configuration
PRIMARY_CLUSTER="production-cluster"
DR_CLUSTER="dr-cluster"
PRIMARY_REGION="us-east-1"
DR_REGION="us-west-2"

echo -e "${RED}=== DISASTER RECOVERY FAILOVER ===${NC}"
echo ""
echo "This will initiate failover from PRIMARY to DR cluster"
echo "Primary Cluster: $PRIMARY_CLUSTER ($PRIMARY_REGION)"
echo "DR Cluster: $DR_CLUSTER ($DR_REGION)"
echo ""
read -p "Are you sure you want to proceed? (yes/no): " CONFIRM

if [ "$CONFIRM" != "yes" ]; then
    echo "Failover cancelled"
    exit 0
fi

# Step 1: Get latest backup
echo -e "${YELLOW}Step 1: Finding latest backup...${NC}"
LATEST_BACKUP=$(velero backup get --output json | jq -r '.items | sort_by(.metadata.creationTimestamp) | last | .metadata.name')
echo "Latest backup: $LATEST_BACKUP"

# Step 2: Switch to DR cluster
echo -e "${YELLOW}Step 2: Switching to DR cluster...${NC}"
aws eks update-kubeconfig --region $DR_REGION --name $DR_CLUSTER

# Step 3: Verify DR cluster is ready
echo -e "${YELLOW}Step 3: Verifying DR cluster status...${NC}"
kubectl get nodes
kubectl get ns

# Step 4: Restore from backup
echo -e "${YELLOW}Step 4: Restoring from backup...${NC}"
RESTORE_NAME="dr-failover-$(date +%Y%m%d-%H%M%S)"
velero restore create $RESTORE_NAME \
    --from-backup $LATEST_BACKUP \
    --wait

# Step 5: Verify applications
echo -e "${YELLOW}Step 5: Verifying applications...${NC}"
kubectl get pods -A
kubectl get svc -A

# Step 6: Update DNS (if applicable)
echo -e "${YELLOW}Step 6: DNS update required${NC}"
echo "Please update your DNS records to point to the DR cluster load balancers"
kubectl get ingress -A

echo -e "${GREEN}Failover completed!${NC}"
echo ""
echo "Next steps:"
echo "1. Verify all applications are running"
echo "2. Update DNS records"
echo "3. Monitor application health"
echo "4. Investigate primary cluster failure"