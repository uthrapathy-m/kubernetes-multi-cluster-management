#!/bin/bash

# Monitoring Stack Installation Script
# Author: Uthrapathy M

set -e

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

# Install Prometheus Stack
print_header "Installing Prometheus Stack"

# Add Helm repo
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

# Create namespace
kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -

# Install kube-prometheus-stack
helm upgrade --install kube-prometheus-stack prometheus-community/kube-prometheus-stack \
    -n monitoring \
    -f "$PROJECT_ROOT/monitoring/prometheus/values.yaml" \
    --wait

print_success "Prometheus stack installed"

# Apply custom alert rules
kubectl apply -f "$PROJECT_ROOT/monitoring/prometheus/alerting-rules.yaml"

# Import Grafana dashboards
print_header "Importing Grafana Dashboards"

# Wait for Grafana to be ready
kubectl wait --for=condition=available --timeout=300s \
    deployment/kube-prometheus-stack-grafana -n monitoring

# Create ConfigMaps for dashboards
for dashboard in "$PROJECT_ROOT"/monitoring/grafana/dashboards/*.json; do
    dashboard_name=$(basename "$dashboard" .json)
    kubectl create configmap "grafana-dashboard-$dashboard_name" \
        --from-file="$dashboard" \
        -n monitoring \
        --dry-run=client -o yaml | kubectl apply -f -
    
    # Label for Grafana to pick up
    kubectl label configmap "grafana-dashboard-$dashboard_name" \
        grafana_dashboard=1 \
        -n monitoring --overwrite
    
    print_success "Dashboard $dashboard_name imported"
done

# Display access information
print_header "Monitoring Access Information"

GRAFANA_PASSWORD=$(kubectl get secret -n monitoring kube-prometheus-stack-grafana \
    -o jsonpath="{.data.admin-password}" | base64 -d)

echo "Grafana URL: http://localhost:3000"
echo "Username: admin"
echo "Password: $GRAFANA_PASSWORD"
echo ""
echo "To access Grafana:"
echo "  kubectl port-forward -n monitoring svc/kube-prometheus-stack-grafana 3000:80"
echo ""
echo "Prometheus URL: http://localhost:9090"
echo "To access Prometheus:"
echo "  kubectl port-forward -n monitoring svc/kube-prometheus-stack-prometheus 9090:9090"

print_success "Monitoring stack installation complete!"