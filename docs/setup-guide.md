# Setup Guide

Complete guide to set up the Kubernetes Multi-Cluster Management system from scratch.

## Prerequisites

### Required Tools

Install the following tools before proceeding:
```bash
# kubectl
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
chmod +x kubectl
sudo mv kubectl /usr/local/bin/

# helm
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

# terraform
wget https://releases.hashicorp.com/terraform/1.5.0/terraform_1.5.0_linux_amd64.zip
unzip terraform_1.5.0_linux_amd64.zip
sudo mv terraform /usr/local/bin/

# aws-cli
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install

# argocd CLI
curl -sSL -o argocd https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-amd64
chmod +x argocd
sudo mv argocd /usr/local/bin/

# velero
wget https://github.com/vmware-tanzu/velero/releases/download/v1.12.0/velero-v1.12.0-linux-amd64.tar.gz
tar -xvf velero-v1.12.0-linux-amd64.tar.gz
sudo mv velero-v1.12.0-linux-amd64/velero /usr/local/bin/
```

### AWS Configuration
```bash
# Configure AWS credentials
aws configure

# Verify access
aws sts get-caller-identity
```

## Step-by-Step Setup

### Step 1: Clone Repository
```bash
git clone https://github.com/uthrapathy-m/kubernetes-multi-cluster-management.git
cd kubernetes-multi-cluster-management
```

### Step 2: Configure Terraform Backend
```bash
# Create S3 bucket for Terraform state
aws s3 mb s3://uthrapathy-terraform-state --region us-east-1

# Enable versioning
aws s3api put-bucket-versioning \
    --bucket uthrapathy-terraform-state \
    --versioning-configuration Status=Enabled
```

### Step 3: Deploy Infrastructure
```bash
cd terraform/aws

# Initialize Terraform
terraform init

# Review the plan
terraform plan

# Apply the configuration
terraform apply
```

**Expected Output:**
- 3 EKS clusters created
- VPCs and networking configured
- IAM roles created
- Node groups provisioned

**Time Required:** 20-30 minutes

### Step 4: Configure kubectl
```bash
# Production cluster
aws eks update-kubeconfig --region us-east-1 --name production-cluster

# Staging cluster
aws eks update-kubeconfig --region us-east-1 --name staging-cluster

# DR cluster
aws eks update-kubeconfig --region us-west-2 --name dr-cluster

# Verify access
kubectl get nodes
```

### Step 5: Install ArgoCD
```bash
# Run installation script
./scripts/install-argocd.sh

# Access ArgoCD UI
kubectl port-forward svc/argocd-server -n argocd 8080:443

# Get initial password
kubectl -n argocd get secret argocd-initial-admin-secret \
    -o jsonpath="{.data.password}" | base64 -d

# Login to ArgoCD
argocd login localhost:8080
```

### Step 6: Install Monitoring Stack
```bash
# Run installation script
./scripts/install-monitoring.sh

# Access Grafana
kubectl port-forward -n monitoring svc/kube-prometheus-stack-grafana 3000:80

# Get Grafana password
kubectl get secret -n monitoring kube-prometheus-stack-grafana \
    -o jsonpath="{.data.admin-password}" | base64 -d
```

### Step 7: Install Velero
```bash
# Set AWS credentials
export AWS_ACCESS_KEY_ID=<your-key>
export AWS_SECRET_ACCESS_KEY=<your-secret>

# Run installation script
./scripts/install-velero.sh

# Verify installation
velero backup-location get
velero schedule get
```

### Step 8: Deploy Sample Application
```bash
# ArgoCD will automatically deploy from Git
# Verify deployment
kubectl get applications -n argocd

# Check application pods
kubectl get pods -n production
kubectl get pods -n staging
```

## Verification Checklist

- [ ] All clusters are accessible via kubectl
- [ ] ArgoCD is running and accessible
- [ ] All ArgoCD applications are synced
- [ ] Prometheus is collecting metrics
- [ ] Grafana dashboards are visible
- [ ] Velero backups are running
- [ ] Sample application is deployed
- [ ] Monitoring alerts are configured

## Troubleshooting

### Issue: Terraform fails to create clusters

**Solution:**
```bash
# Check AWS quotas
aws service-quotas list-service-quotas \
    --service-code eks

# Verify IAM permissions
aws iam get-user
```

### Issue: ArgoCD applications out of sync

**Solution:**
```bash
# Manually sync
argocd app sync <app-name>

# Check sync status
argocd app get <app-name>

# View logs
kubectl logs -n argocd deployment/argocd-application-controller
```

### Issue: Monitoring stack pods not starting

**Solution:**
```bash
# Check PVC status
kubectl get pvc -n monitoring

# Check storage class
kubectl get sc

# View pod logs
kubectl logs -n monitoring <pod-name>
```

## Next Steps

1. **Configure DNS:** Set up DNS records for ingress
2. **Enable SSL:** Install cert-manager for HTTPS
3. **Set up CI/CD:** Configure GitHub Actions
4. **Test DR:** Run disaster recovery test
5. **Configure Alerts:** Set up Slack/email notifications

## Additional Resources

- [ArgoCD Documentation](https://argo-cd.readthedocs.io/)
- [Prometheus Documentation](https://prometheus.io/docs/)
- [Velero Documentation](https://velero.io/docs/)
- [EKS Best Practices](https://aws.github.io/aws-eks-best-practices/)