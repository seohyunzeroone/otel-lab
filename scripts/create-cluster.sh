#!/bin/bash
set -e

CLUSTER_NAME="otel-lab"
REGION="ap-northeast-2"

echo "Creating EKS cluster: $CLUSTER_NAME"

eksctl create cluster \
  --name $CLUSTER_NAME \
  --region $REGION \
  --nodegroup-name ng-spot \
  --node-type t3.small \
  --nodes 2 \
  --nodes-min 1 \
  --nodes-max 3 \
  --spot \
  --managed

echo "Cluster created successfully!"
echo "Updating kubeconfig..."
aws eks update-kubeconfig --name $CLUSTER_NAME --region $REGION

echo "Done! Run 'kubectl get nodes' to verify."
