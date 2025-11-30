# Disaster Recovery Procedures

## Table of Contents
1. [Overview](#overview)
2. [Backup Strategy](#backup-strategy)
3. [Restore Procedures](#restore-procedures)
4. [Failover Procedures](#failover-procedures)
5. [Testing](#testing)

## Overview

This document outlines the disaster recovery procedures for our Kubernetes multi-cluster environment.

### Backup Schedule
- **Hourly**: Production namespace
- **Daily**: All namespaces (production, staging, monitoring, argocd)
- **Retention**: 30 days for daily, 7 days for hourly

## Backup Strategy

### Automated Backups
Velero schedules run automatically:
```bash
# View backup schedules
velero schedule get

# View backups
velero backup get
```

### Manual Backup
```bash
# Run manual backup
./disaster-recovery/scripts/backup.sh
```

## Restore Procedures

### Full Cluster Restore

1. **List available backups**:
```bash
velero backup get
```

2. **Restore from backup**:
```bash
./disaster-recovery/scripts/restore.sh <backup-name>
```

3. **Verify restore**:
```bash
kubectl get pods -A
kubectl get pvc -A
```

### Namespace-Specific Restore
```bash
velero restore create <restore-name> \
  --from-backup <backup-name> \
  --include-namespaces production
```

### Selective Resource Restore
```bash
velero restore create <restore-name> \
  --from-backup <backup-name> \
  --include-resources deployments,services,configmaps
```

## Failover Procedures

### When to Failover

Initiate failover when:
- Primary cluster is completely unavailable
- Primary region has an outage
- Data corruption in primary cluster
- Security incident requiring isolation

### Failover Steps

1. **Execute failover script**:
```bash
./disaster-recovery/scripts/failover.sh
```

2. **Manual verification**:
```bash
# Switch context to DR cluster
aws eks update-kubeconfig --region us-west-2 --name dr-cluster

# Verify all pods are running
kubectl get pods -A

# Check services
kubectl get svc -A

# Verify ingress
kubectl get ingress -A
```

3. **Update DNS**:
- Update Route53 or your DNS provider
- Point domains to DR cluster load balancers
- Verify DNS propagation

4. **Monitor applications**:
```bash
# Check ArgoCD sync status
kubectl get applications -n argocd

# View Grafana dashboards
kubectl port-forward -n monitoring svc/grafana 3000:80
```

## Testing

### Monthly DR Test

Execute monthly DR tests:
```bash
# 1. Create test backup
velero backup create dr-test-$(date +%Y%m%d)

# 2. Restore to DR cluster
velero restore create dr-test-restore \
  --from-backup dr-test-$(date +%Y%m%d)

# 3. Verify applications
kubectl get pods -n production

# 4. Document results
```

### RTO/RPO Targets

- **RTO (Recovery Time Objective)**: 15 minutes
- **RPO (Recovery Point Objective)**: 1 hour

### Test Checklist

- [ ] Backup creation successful
- [ ] Backup stored in both regions
- [ ] Restore completes within RTO
- [ ] All applications healthy after restore
- [ ] Data integrity verified
- [ ] Monitoring and alerting functional
- [ ] DNS failover tested
- [ ] Documentation updated

## Rollback Procedures

If failover causes issues:
```bash
# 1. Switch back to primary cluster
aws eks update-kubeconfig --region us-east-1 --name production-cluster

# 2. Verify primary cluster health
kubectl get nodes
kubectl get pods -A

# 3. Update DNS back to primary
# Update Route53 records

# 4. Monitor stability
```

## Emergency Contacts

- **DevOps Team Lead**: [Contact info]
- **Cloud Infrastructure**: [Contact info]
- **AWS Support**: [Support case link]

## Post-Incident

After any DR event:

1. Create incident report
2. Update runbooks
3. Review and improve procedures
4. Schedule post-mortem meeting
5. Update disaster recovery plan