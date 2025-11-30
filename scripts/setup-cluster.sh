#!/bin/bash

# Kubernetes Multi-Cluster Setup Script
# Author: Uthrapathy M
# Purpose: Automated cluster setup and configuration

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Functions
print_header() {
    echo ""
    echo -e "${BLUE}============================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}============================================${NC}"
    echo ""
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

check_prerequisites() {
    print_header "Checking Prerequisites"
    
    local missing_tools=()
    
    # Check required tools
    for tool in kubectl helm terraform aws velero argocd jq; do
        if ! command -v $tool &> /dev/null; then
            missing_tools+=($tool)
            print_error "$tool is not installed"
        else
            print_success "$tool is installed"
        fi
    done
    
    if [ ${#missing_tools[@]} -ne 0 ]; then
        print_error "Missing required tools: ${missing_tools[*]}"
        exit 1
    fi
}

setup_infrastructure() {
    print_header "Setting Up Infrastructure with Terraform"
    
    cd "$PROJECT_ROOT/terraform/aws"
    
    print_info "Initializing Terraform..."
    terraform init
    
    print_info "Planning infrastructure..."
    terraform plan -out=tfplan
    
    read -p "Apply Terraform plan? (yes/no): " CONFIRM
    if [ "$CONFIRM" == "yes" ]; then
        terraform apply tfplan
        print_success "Infrastructure created"
    else
        print_info "Terraform apply cancelled"
        exit 0
    fi
    
    # Configure kubectl for all clusters
    print_info "Configuring kubectl..."
    aws eks update-kubeconfig --region us-east-1 --name production-cluster
    aws eks update-kubeconfig --region us-east-1 --name staging-cluster
    aws eks update-kubeconfig --region us-west-2 --name dr-cluster
    
    print_success "Kubectl configured for all clusters"
}

install_aws_load_balancer_controller() {
    print_header "Installing AWS Load Balancer Controller"
    
    local cluster_name=$1
    
    # Add EKS chart repo
    helm repo add eks https://aws.github.io/eks-charts
    helm repo update
    
    # Install AWS Load Balancer Controller
    helm upgrade --install aws-load-balancer-controller eks/aws-load-balancer-controller \
        -n kube-system \
        --set clusterName=$cluster_name \
        --set serviceAccount.create=false \
        --set serviceAccount.name=aws-load-balancer-controller
    
    print_success "AWS Load Balancer Controller installed"
}

install_ebs_csi_driver() {
    print_header "Installing EBS CSI Driver"
    
    helm repo add aws-ebs-csi-driver https://kubernetes-sigs.github.io/aws-ebs-csi-driver
    helm repo update
    
    helm upgrade --install aws-ebs-csi-driver aws-ebs-csi-driver/aws-ebs-csi-driver \
        -n kube-system \
        --set enableVolumeScheduling=true \
        --set enableVolumeResizing=true \
        --set enableVolumeSnapshot=true
    
    print_success "EBS CSI Driver installed"
}

setup_cluster_addons() {
    print_header "Setting Up Cluster Add-ons"
    
    for context in production-cluster staging-cluster dr-cluster; do
        print_info "Setting up add-ons for $context"
        kubectl config use-context $context
        
        install_aws_load_balancer_controller $context
        install_ebs_csi_driver
    done
}

create_namespaces() {
    print_header "Creating Namespaces"
    
    local namespaces=("production" "staging" "monitoring" "argocd" "velero")
    
    for ns in "${namespaces[@]}"; do
        kubectl create namespace $ns --dry-run=client -o yaml | kubectl apply -f -
        print_success "Namespace $ns created"
    done
}

main() {
    print_header "Kubernetes Multi-Cluster Setup"
    
    check_prerequisites
    setup_infrastructure
    setup_cluster_addons
    create_namespaces
    
    print_header "Setup Complete!"
    print_success "Clusters are ready"
    print_info "Next steps:"
    echo "  1. Run: ./scripts/install-argocd.sh"
    echo "  2. Run: ./scripts/install-monitoring.sh"
    echo "  3. Run: ./scripts/install-velero.sh"
}

main "$@"