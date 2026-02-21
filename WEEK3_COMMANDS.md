# Week 3 - Monitoring Commands

## After terraform apply completes

### Deploy Monitoring Stack
```bash
./deploy-monitoring.sh
# Takes 5-10 minutes
# Installs Prometheus + Grafana + AlertManager
```

### Access Grafana
```bash
# Terminal 1: Port-forward
./access-grafana.sh

# Browser: http://localhost:3000
# Username: admin
# Password: admin123
```

### Setup CloudWatch (Optional)
```bash
./setup-cloudwatch.sh
# View in AWS Console
```

## Useful Commands

### View Monitoring Pods
```bash
kubectl get pods -n monitoring
kubectl logs -n monitoring <pod-name>
```

### Check Prometheus
```bash
kubectl port-forward -n monitoring svc/monitoring-kube-prometheus-prometheus 9090:9090
# Open: http://localhost:9090
```

### Check AlertManager
```bash
kubectl port-forward -n monitoring svc/monitoring-kube-prometheus-alertmanager 9093:9093
# Open: http://localhost:9093
```

### Uninstall Monitoring
```bash
helm uninstall monitoring -n monitoring
kubectl delete namespace monitoring
```

## Dashboards to Import

1. **Kubernetes Cluster Monitoring** - ID: 15760
2. **Node Exporter Full** - ID: 1860
3. **Prometheus Stats** - ID: 2
4. **Pod Monitoring** - ID: 15661

Import: Grafana → Dashboards → Import → Enter ID
