#!/bin/bash

if [ -z "$1" ]; then
    echo "Usage: ./port-forward.sh <service>"
    echo ""
    echo "Services:"
    echo "  qdrant       - Qdrant API (6333)"
    echo "  grafana      - Grafana dashboard (3000)"
    echo "  prometheus   - Prometheus UI (9090)"
    exit 1
fi

case "$1" in
    qdrant)
        echo "🔗 Port-forwarding Qdrant..."
        echo "   Access: http://localhost:6333"
        echo "   Press Ctrl+C to stop"
        echo ""
        kubectl port-forward svc/qdrant 6333:6333
        ;;
    grafana)
        echo "🔗 Port-forwarding Grafana..."
        echo "   Access: http://localhost:3000"
        echo "   Username: admin"
        echo "   Password: admin123"
        echo "   Press Ctrl+C to stop"
        echo ""
        kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80
        ;;
    prometheus)
        echo "🔗 Port-forwarding Prometheus..."
        echo "   Access: http://localhost:9090"
        echo "   Press Ctrl+C to stop"
        echo ""
        kubectl port-forward -n monitoring svc/monitoring-kube-prometheus-prometheus 9090:9090
        ;;
    *)
        echo "Unknown service: $1"
        exit 1
        ;;
esac
