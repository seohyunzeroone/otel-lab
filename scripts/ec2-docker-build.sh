#!/bin/bash
# EC2에서 실행할 Docker 빌드 스크립트

set -e

# Docker 설치
sudo yum update -y
sudo yum install -y docker
sudo systemctl start docker
sudo usermod -aG docker ec2-user

# AWS CLI v2 설치 (ECR 로그인용)
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install --update

# 앱 파일 생성
mkdir -p otel-lab/app
cd otel-lab

cat > app/requirements.txt << 'EOF'
fastapi==0.109.0
uvicorn==0.27.0
opentelemetry-api==1.22.0
opentelemetry-sdk==1.22.0
opentelemetry-instrumentation-fastapi==0.43b0
opentelemetry-exporter-otlp==1.22.0
EOF

cat > app/main.py << 'EOF'
from fastapi import FastAPI
from opentelemetry import trace
from opentelemetry.sdk.trace import TracerProvider
from opentelemetry.sdk.trace.export import BatchSpanProcessor
from opentelemetry.exporter.otlp.proto.grpc.trace_exporter import OTLPSpanExporter
from opentelemetry.instrumentation.fastapi import FastAPIInstrumentor
from opentelemetry.sdk.resources import Resource
import os

resource = Resource.create({"service.name": os.getenv("OTEL_SERVICE_NAME", "fastapi-app")})
provider = TracerProvider(resource=resource)
otlp_exporter = OTLPSpanExporter(endpoint=os.getenv("OTEL_EXPORTER_OTLP_ENDPOINT", "http://localhost:4317"), insecure=True)
provider.add_span_processor(BatchSpanProcessor(otlp_exporter))
trace.set_tracer_provider(provider)

app = FastAPI(title="OTel Lab")
FastAPIInstrumentor.instrument_app(app)

@app.get("/")
def root():
    return {"message": "Hello World"}

@app.get("/health")
def health():
    return {"status": "ok"}
EOF

cat > Dockerfile << 'EOF'
FROM python:3.11-slim
WORKDIR /app
COPY app/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app/ .
EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
EOF

# ECR 로그인 및 빌드
ACCOUNT_ID=<YOUR_ACCOUNT_ID>  # TODO: 본인 AWS 계정 ID로 변경
REGION=ap-northeast-2

aws ecr get-login-password --region $REGION | sudo docker login --username AWS --password-stdin $ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com

sudo docker build -t otel-lab .
sudo docker tag otel-lab:latest $ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com/otel-lab:latest
sudo docker push $ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com/otel-lab:latest

echo "✅ Docker image pushed to ECR!"
