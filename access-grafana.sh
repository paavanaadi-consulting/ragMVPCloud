#!/bin/bash

echo "🌐 Starting Grafana port-forward..."
echo ""
echo "Access Grafana at: http://localhost:3000"
echo "Username: admin"
echo "Password: admin123"
echo ""
echo "Press Ctrl+C to stop"
echo ""

kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80
