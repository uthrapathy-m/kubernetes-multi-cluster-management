#!/bin/bash

# ArgoCD Installation Script
# Author: Uthrapathy M

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

print_header() {
    echo -e "${BLUE}============================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}============================================${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_info() {
    echo -e "${YELLOW}ℹ $1${NC}"
}

# Install ArgoCD
print_header "Installing ArgoCD"

# Create namespace
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -

# Install ArgoCD
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# Wait for ArgoCD to be ready
print_info "Waiting for ArgoCD to be ready..."
kubectl wait --for=condition=available --timeout=300s \
    deployment/argocd-server -n argocd

# Apply custom configurations
kubectl apply -f "$PROJECT_ROOT/argocd/install/argocd-install.yaml"

print_success "ArgoCD installed"

# Register additional clusters
print_header "Registering Clusters with ArgoCD"

# Get ArgoCD admin password
ARGOCD_PASSWORD=$(kubectl -n argocd get secret argocd-initial-admin-secret \
    -o jsonpath="{.data.password}" | base64 -d)

# Login to ArgoCD
argocd login --core

# Add staging cluster
print_info "Adding staging cluster..."
kubectl config use-context staging-cluster
argocd cluster add staging-cluster --name staging

# Add DR cluster
print_info "Adding DR cluster..."
kubectl config use-context dr-cluster
argocd cluster add dr-cluster --name dr

# Switch back to production
kubectl config use-context production-cluster

print_success "Clusters registered"

# Install applications
print_header "Installing ArgoCD Applications"

kubectl apply -f "$PROJECT_ROOT/argocd/projects/projects.yaml"
kubectl apply -f "$PROJECT_ROOT/argocd/applications/app-of-apps.yaml"

print_success "Applications configured"

# Display access information
print_header "ArgoCD Access Information"

echo "ArgoCD Server: https://localhost:8080"
echo "Username: admin"
echo "Password: $ARGOCD_PASSWORD"
echo ""
echo "To access ArgoCD UI, run:"
echo "  kubectl port-forward svc/argocd-server -n argocd 8080:443"
echo ""
echo "To login via CLI:"
echo "  argocd login localhost:8080 --username admin --password $ARGOCD_PASSWORD --insecure"

print_success "ArgoCD installation complete!"