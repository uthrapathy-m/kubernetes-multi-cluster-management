#!/bin/bash

# Cluster Health Check Script
# Author: Uthrapathy M

set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

check_cluster() {
    local cluster=$1
    echo "=== Checking $cluster ==="
    
    kubectl config use-context $cluster
    
    # Check nodes
    echo "Nodes:"
    kubectl get nodes
    
    # Check pods
    echo ""
    echo "Pods not in Running state:"
    kubectl get pods -A | grep -v Running | grep -v Completed || echo "All pods running"
    
    # Check ArgoCD apps
    echo ""
    echo "ArgoCD Applications:"
    kubectl get applications -n argocd 2>/dev/null || echo "ArgoCD not installed"
    
    # Check PVCs
    echo ""
    echo "PVC Status:"
    kubectl get pvc -A
    
    echo ""
}

echo "=== Kubernetes Multi-Cluster Health Check ==="
echo ""

for cluster in production-cluster staging-cluster dr-cluster; do
    check_cluster $cluster
done

echo "=== Health Check Complete ==="