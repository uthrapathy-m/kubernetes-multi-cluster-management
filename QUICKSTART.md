# Quick Start Guide

Get up and running in 30 minutes!

## Prerequisites

- AWS Account with admin access
- Tools installed: kubectl, helm, terraform, aws-cli, argocd, velero

## Setup Steps

### 1. Clone and Configure (5 min)
```bash
git clone https://github.com/uthrapathy-m/kubernetes-multi-cluster-management.git
cd kubernetes-multi-cluster-management

# Configure AWS
aws configure
```

### 2. Deploy Infrastructure (15 min)
```bash
# One-command setup
./scripts/setup-cluster.sh
```

### 3. Install Components (10 min)
```bash
# Install ArgoCD
./scripts/install-argocd.sh

# Install Monitoring
./scripts/install-monitoring.sh

# Install Velero
export AWS_ACCESS_KEY_ID=<your-key>
export AWS_SECRET_ACCESS_KEY=<your-secret>
./scripts/install-velero.sh
```

### 4. Verify Deployment
```bash
# Check all components
./scripts/health-check.sh
```

### 5. Access Dashboards
```bash
# ArgoCD
kubectl port-forward svc/argocd-server -n argocd 8080:443
# Visit: https://localhost:8080

# Grafana
kubectl port-forward -n monitoring svc/kube-prometheus-stack-grafana 3000:80
# Visit: http://localhost:3000
```

## What's Next?

- ✅ Deploy your first application
- ✅ Configure monitoring alerts
- ✅ Test disaster recovery
- ✅ Set up CI/CD pipelines

## Need Help?

- 📖 Read the [Full Documentation](docs/setup-guide.md)
- 🐛 Report issues on GitHub
- 💬 Join discussions

Happy deploying! 🚀