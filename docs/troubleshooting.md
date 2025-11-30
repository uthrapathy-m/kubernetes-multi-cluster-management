# Troubleshooting Guide

## Common Issues and Solutions

### Cluster Issues

#### Issue: Nodes not joining cluster

**Symptoms:**
- Nodes show as "NotReady"
- Pods stuck in "Pending" state

**Diagnosis:**
```bash
kubectl get nodes
kubectl describe node <node-name>
kubectl get pods -A | grep -v Running
```

**Solutions:**

1. Check node IAM permissions:
```bash
aws iam get-role --role-name <node-role-name>
```

2. Verify security groups:
```bash
aws ec2 describe-security-groups --group-ids <sg-id>
```

3. Check node logs:
```bash
aws ssm start-session --target <instance-id>
journalctl -u kubelet
```

#### Issue: High memory/CPU usage

**Diagnosis:**
```bash
# Top pods by CPU
kubectl top pods -A --sort-by=cpu

# Top pods by memory
kubectl top pods -A --sort-by=memory

# Node resources
kubectl top nodes
```

**Solutions:**

1. Scale down non-critical pods:
```bash
kubectl scale deployment <deployment-name> --replicas=1
```

2. Adjust resource limits:
```yaml
resources:
  limits:
    memory: "512Mi"
    cpu: "500m"
```

3. Add more nodes:
```bash
aws eks update-nodegroup-config \
    --cluster-name production-cluster \
    --nodegroup-name general \
    --scaling-config desiredSize=5
```

### ArgoCD Issues

#### Issue: Applications out of sync

**Diagnosis:**
```bash
argocd app list
argocd app get <app-name>
argocd app diff <app-name>
```

**Solutions:**

1. Manual sync:
```bash
argocd app sync <app-name> --prune
```

2. Check sync policy:
```yaml
syncPolicy:
  automated:
    prune: true
    selfHeal: true
```

3. View application logs:
```bash
kubectl logs -n argocd deployment/argocd-application-controller
```

#### Issue: ArgoCD UI not accessible

**Diagnosis:**
```bash
kubectl get pods -n argocd
kubectl get svc -n argocd
```

**Solutions:**

1. Check if pods are running:
```bash
kubectl get pods -n argocd
```

2. Restart ArgoCD server:
```bash
kubectl rollout restart deployment/argocd-server -n argocd
```

3. Check ingress:
```bash
kubectl get ingress -n argocd
```

### Monitoring Issues

#### Issue: Prometheus not scraping metrics

**Diagnosis:**
```bash
# Check targets in Prometheus
kubectl port-forward -n monitoring svc/prometheus-kube-prometheus-prometheus 9090:9090
# Visit http://localhost:9090/targets

# Check ServiceMonitor
kubectl get servicemonitor -A
```

**Solutions:**

1. Verify labels match:
```yaml
# ServiceMonitor selector
selector:
  matchLabels:
    app: sample-app

# Service labels
labels:
  app: sample-app
```

2. Check network policies:
```bash
kubectl get networkpolicy -A
```

#### Issue: Grafana dashboards not loading

**Diagnosis:**
```bash
kubectl logs -n monitoring deployment/kube-prometheus-stack-grafana
```

**Solutions:**

1. Verify datasource:
```bash
kubectl get cm -n monitoring grafana-datasources
```

2. Reimport dashboards:
```bash
kubectl delete cm -n monitoring grafana-dashboard-*
kubectl apply -f monitoring/grafana/dashboards/
```

### Backup and Recovery Issues

#### Issue: Velero backup fails

**Diagnosis:**
```bash
velero backup describe <backup-name>
velero backup logs <backup-name>
```

**Solutions:**

1. Check S3 permissions:
```bash
aws s3 ls s3://k8s-backup-velero-uthrapathy
```

2. Verify credentials:
```bash
kubectl get secret cloud-credentials -n velero -o yaml
```

3. Check Velero logs:
```bash
kubectl logs deployment/velero -n velero
```

#### Issue: Restore fails

**Diagnosis:**
```bash
velero restore describe <restore-name>
velero restore logs <restore-name>
```

**Solutions:**

1. Check for conflicts:
```bash
kubectl get all -n <namespace>
```

2. Delete existing resources:
```bash
kubectl delete namespace <namespace>
```

3. Restore with different namespace:
```bash
velero restore create --from-backup <backup-name> \
    --namespace-mappings old-ns:new-ns
```

### Application Issues

#### Issue: Pods crashing

**Diagnosis:**
```bash
kubectl get pods -n <namespace>
kubectl describe pod <pod-name> -n <namespace>
kubectl logs <pod-name> -n <namespace>
kubectl logs <pod-name> -n <namespace> --previous
```

**Solutions:**

1. Check resource limits:
```bash
kubectl describe pod <pod-name> | grep -A5 Limits
```

2. Check liveness/readiness probes:
```yaml
livenessProbe:
  httpGet:
    path: /healthz
    port: 8080
  initialDelaySeconds: 30
```

3. Review application logs:
```bash
kubectl logs -f <pod-name>
```

#### Issue: Service not accessible

**Diagnosis:**
```bash
kubectl get svc -n <namespace>
kubectl get endpoints -n <namespace>
kubectl describe svc <service-name> -n <namespace>
```

**Solutions:**

1. Check selector labels:
```yaml
selector:
  app: sample-app
```

2. Verify port configuration:
```yaml
ports:
- port: 80
  targetPort: 8080
```

3. Test connectivity:
```bash
kubectl run test-pod --image=busybox -it --rm -- wget -O- <service-name>
```

### Network Issues

#### Issue: Pods can't communicate

**Diagnosis:**
```bash
# Test DNS
kubectl run -it --rm debug --image=busybox --restart=Never -- nslookup kubernetes.default

# Test connectivity
kubectl run -it --rm debug --image=nicolaka/netshoot --restart=Never -- bash
```

**Solutions:**

1. Check network policies:
```bash
kubectl get networkpolicy -A
```

2. Verify CNI:
```bash
kubectl get pods -n kube-system | grep aws-node
```

3. Check security groups:
```bash
aws ec2 describe-security-groups
```

## Debug Commands Cheat Sheet
```bash
# Pod debugging
kubectl get pods -A
kubectl describe pod <pod-name>
kubectl logs <pod-name>
kubectl exec -it <pod-name> -- bash

# Service debugging
kubectl get svc -A
kubectl get endpoints
kubectl describe svc <service-name>

# Node debugging
kubectl get nodes
kubectl describe node <node-name>
kubectl top nodes

# Events
kubectl get events --sort-by='.lastTimestamp'
kubectl get events -n <namespace> --watch

# Resource usage
kubectl top pods
kubectl top nodes
kubectl describe node <node-name> | grep -A5 "Allocated resources"

# Network debugging
kubectl run -it --rm debug --image=nicolaka/netshoot -- bash
kubectl exec -it <pod-name> -- ping <service-name>

# Logs
kubectl logs -f <pod-name>
kubectl logs <pod-name> --previous
kubectl logs -l app=<app-name>
```

## Getting Help

If issues persist:

1. Check GitHub Issues
2. Review application logs
3. Check AWS Support
4. Contact DevOps team

## Emergency Contacts

- **DevOps Lead:** uthrapathy.m@example.com
- **AWS Support:** support.aws.amazon.com
- **On-Call:** [PagerDuty/OpsGenie link]