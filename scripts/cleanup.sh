#!/bin/bash
set -e

CLUSTER_NAME="otel-lab"
REGION="ap-northeast-2"
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

echo "⚠️  WARNING: This will delete all resources!"
echo "Press Ctrl+C to cancel, or wait 5 seconds to continue..."
sleep 5

echo "1. Deleting EKS cluster..."
eksctl delete cluster --name $CLUSTER_NAME --region $REGION || echo "EKS cluster not found"

echo "2. Deleting ECR repository..."
aws ecr delete-repository --repository-name otel-lab --region $REGION --force 2>/dev/null || echo "ECR repo not found"

echo "3. Deleting EC2 instance (Docker builder)..."
INSTANCE_ID=$(aws ec2 describe-instances --filters "Name=tag:Name,Values=otel-lab-builder" "Name=instance-state-name,Values=running" --query "Reservations[0].Instances[0].InstanceId" --output text --region $REGION 2>/dev/null)
if [ "$INSTANCE_ID" != "None" ] && [ -n "$INSTANCE_ID" ]; then
  aws ec2 terminate-instances --instance-ids $INSTANCE_ID --region $REGION
  echo "EC2 instance $INSTANCE_ID terminated"
else
  echo "No EC2 instance found"
fi

echo "4. Deleting IAM resources..."
aws iam remove-role-from-instance-profile --instance-profile-name otel-lab-ec2-profile --role-name otel-lab-ec2-role 2>/dev/null || true
aws iam delete-instance-profile --instance-profile-name otel-lab-ec2-profile 2>/dev/null || true
aws iam detach-role-policy --role-name otel-lab-ec2-role --policy-arn arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryFullAccess 2>/dev/null || true
aws iam delete-role --role-name otel-lab-ec2-role 2>/dev/null || true

echo "5. Deleting key pair..."
aws ec2 delete-key-pair --key-name otel-lab-key --region $REGION 2>/dev/null || true
rm -f otel-lab-key.pem

echo "✅ Cleanup complete! All resources deleted."
