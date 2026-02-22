#!/bin/bash

if [ -z "$1" ]; then
    echo "Usage: ./logs.sh <component>"
    echo ""
    echo "Components:"
    echo "  qdrant       - Qdrant vector database"
    echo "  monitoring   - All monitoring pods"
    echo "  grafana      - Grafana dashboard"
    echo "  prometheus   - Prometheus metrics"
    echo "  all          - All pods"
    exit 1
fi

case "$1" in
    qdrant)
        echo "=== Qdrant Logs ==="
        kubectl logs -l app=qdrant --tail=100 -f
        ;;
    monitoring)
        echo "=== Monitoring Pods ==="
        kubectl get pods -n monitoring
        echo ""
        read -p "Enter pod name: " pod
        kubectl logs -n monitoring $pod --tail=100 -f
        ;;
    grafana)
        echo "=== Grafana Logs ==="
        kubectl logs -n monitoring -l app.kubernetes.io/name=grafana --tail=100 -f
        ;;
    prometheus)
        echo "=== Prometheus Logs ==="
        kubectl logs -n monitoring -l app.kubernetes.io/name=prometheus --tail=100 -f
        ;;
    all)
        echo "=== All Pods ==="
        kubectl get pods -A
        ;;
    *)
        echo "Unknown component: $1"
        exit 1
        ;;
esac
