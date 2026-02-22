.PHONY: help setup deploy destroy check logs test clean

help:
	@echo "RAG MVP Cloud Deployment Toolkit"
	@echo ""
	@echo "Usage: make [target]"
	@echo ""
	@echo "Targets:"
	@echo "  setup         - Install Python dependencies"
	@echo "  deploy        - Deploy EKS cluster"
	@echo "  deploy-qdrant - Deploy Qdrant to cluster"
	@echo "  deploy-monitoring - Deploy monitoring stack"
	@echo "  check         - Check cluster health"
	@echo "  test          - Run all tests"
	@echo "  logs          - View logs (usage: make logs COMPONENT=qdrant)"
	@echo "  destroy       - Destroy cluster"
	@echo "  clean         - Clean local artifacts"

setup:
	@echo "Setting up Python environment..."
	cd backend && python3 -m venv venv
	cd backend && . venv/bin/activate && pip install -r requirements.txt
	@echo "✓ Setup complete"

deploy:
	@./deploy-cluster.sh

deploy-qdrant:
	@./deploy-qdrant.sh

deploy-monitoring:
	@./deploy-monitoring.sh

check:
	@./check-cluster.sh

test:
	@./test-all.sh

logs:
	@./logs.sh $(COMPONENT)

destroy:
	@./destroy-cluster.sh

clean:
	@echo "Cleaning local artifacts..."
	rm -rf backend/venv
	rm -rf postgres_data qdrant_storage redis_data
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete
	@echo "✓ Clean complete"
