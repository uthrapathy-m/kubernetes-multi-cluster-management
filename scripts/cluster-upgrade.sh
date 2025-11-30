#!/bin/bash

# Kubernetes Cluster Upgrade Script
# Author: Uthrapathy M

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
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

# Configuration
CLUSTER_NAME=${1:-"production-cluster"}
NEW_VERSION=${2:-"1.29"}
REGION=${3:-"us-east-1"}

print_header "Kubernetes Cluster Upgrade"
echo "Cluster: $CLUSTER_NAME"
echo "Target Version: $NEW_VERSION"
echo "Region: $REGION"
echo ""

read -p "Continue with upgrade? (yes/no): " CONFIRM
if [ "$CONFIRM" != "yes" ]; then
    print_info "Upgrade cancelled"
    exit 0
fi

# Pre-upgrade checks
print_header "Pre-Upgrade Checks"

print_info "Checking cluster health..."
kubectl get nodes
kubectl get pods -A | grep -v Running | grep -v Completed || true

print_info "Backing up cluster with Velero..."
velero backup create pre-upgrade-$(date +%Y%m%d) \
    --include-namespaces '*' \
    --wait

print_success "Pre-upgrade backup complete"

# Upgrade control plane
print_header "Upgrading EKS Control Plane"

aws eks update-cluster-version \
    --region $REGION \
    --name $CLUSTER_NAME \
    --kubernetes-version $NEW_VERSION

print_info "Waiting for control plane upgrade..."
aws eks wait cluster-active \
    --region $REGION \
    --name $CLUSTER_NAME

print_success "Control plane upgraded"

# Upgrade node groups
print_header "Upgrading Node Groups"

NODE_GROUPS=$(aws eks list-nodegroups \
    --region $REGION \
    --cluster-name $CLUSTER_NAME \
    --query 'nodegroups[*]' \
    --output text)

for ng in $NODE_GROUPS; do
    print_info "Upgrading node group: $ng"
    
    aws eks update-nodegroup-version \
        --region $REGION \
        --cluster-name $CLUSTER_NAME \
        --nodegroup-name $ng \
        --force
    
    print_info "Waiting for node group upgrade..."
    aws eks wait nodegroup-active \
        --region $REGION \
        --cluster-name $CLUSTER_NAME \
        --nodegroup-name $ng
    
    print_success "Node group $ng upgraded"
done

# Post-upgrade verification
print_header "Post-Upgrade Verification"

print_info "Checking cluster version..."
kubectl version --short

print_info "Checking node versions..."
kubectl get nodes -o wide

print_info "Checking pod health..."
kubectl get pods -A | grep -v Running | grep -v Completed || print_success "All pods running"

print_info "Checking ArgoCD sync status..."
kubectl get applications -n argocd

print_success "Cluster upgrade complete!"