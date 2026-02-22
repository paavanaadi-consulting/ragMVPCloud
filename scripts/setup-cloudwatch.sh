#!/bin/bash
set -e

echo "=== CloudWatch Container Insights Setup ==="

# Step 1: Create namespace
echo "Step 1: Creating amazon-cloudwatch namespace..."
kubectl create namespace amazon-cloudwatch --dry-run=client -o yaml | kubectl apply -f -

# Step 2: Download and apply CloudWatch manifests
echo "Step 2: Installing CloudWatch agent and Fluentd..."
kubectl apply -f https://raw.githubusercontent.com/aws-samples/amazon-cloudwatch-container-insights/latest/k8s-deployment-manifest-templates/deployment-mode/daemonset/container-insights-monitoring/cloudwatch-namespace.yaml

kubectl apply -f https://raw.githubusercontent.com/aws-samples/amazon-cloudwatch-container-insights/latest/k8s-deployment-manifest-templates/deployment-mode/daemonset/container-insights-monitoring/cwagent/cwagent-serviceaccount.yaml

kubectl apply -f https://raw.githubusercontent.com/aws-samples/amazon-cloudwatch-container-insights/latest/k8s-deployment-manifest-templates/deployment-mode/daemonset/container-insights-monitoring/cwagent/cwagent-configmap.yaml

kubectl apply -f https://raw.githubusercontent.com/aws-samples/amazon-cloudwatch-container-insights/latest/k8s-deployment-manifest-templates/deployment-mode/daemonset/container-insights-monitoring/cwagent/cwagent-daemonset.yaml

kubectl apply -f https://raw.githubusercontent.com/aws-samples/amazon-cloudwatch-container-insights/latest/k8s-deployment-manifest-templates/deployment-mode/daemonset/container-insights-monitoring/fluentd/fluentd-configmap-cluster-info.yaml

kubectl apply -f https://raw.githubusercontent.com/aws-samples/amazon-cloudwatch-container-insights/latest/k8s-deployment-manifest-templates/deployment-mode/daemonset/container-insights-monitoring/fluentd/fluentd-configmap.yaml

kubectl apply -f https://raw.githubusercontent.com/aws-samples/amazon-cloudwatch-container-insights/latest/k8s-deployment-manifest-templates/deployment-mode/daemonset/container-insights-monitoring/fluentd/fluentd-daemonset.yaml

# Step 3: Wait for pods
echo ""
echo "Step 3: Waiting for CloudWatch pods to be ready..."
sleep 30
kubectl get pods -n amazon-cloudwatch

echo ""
echo "✅ CloudWatch Container Insights installed!"
echo ""
echo "View metrics in AWS Console:"
echo "https://console.aws.amazon.com/cloudwatch/home?region=us-east-1#container-insights:infrastructure"
