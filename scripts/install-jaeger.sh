#!/bin/bash
set -e

echo "Installing Jaeger..."

kubectl create namespace otel-lab 2>/dev/null || echo "Namespace already exists"
kubectl apply -f jaeger/jaeger-all-in-one.yaml

echo "Waiting for Jaeger to be ready..."
kubectl wait --for=condition=available --timeout=120s deployment/jaeger -n otel-lab

echo "Jaeger installed!"
echo ""
echo "To access Jaeger UI:"
echo "  kubectl port-forward svc/jaeger-query -n otel-lab 16686:16686"
echo "  Then open: http://localhost:16686"
