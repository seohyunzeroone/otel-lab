# OpenTelemetry + Jaeger EKS 실습

FastAPI 앱을 EKS에 배포하고 OpenTelemetry + Jaeger로 분산 트레이싱을 실습하는 프로젝트

## 아키텍처

```
GitHub Actions (CI) → ECR → EKS ← ArgoCD (CD)
                              ↓
                    FastAPI App ──→ Jaeger
                    (OpenTelemetry)
```

## 구성 요소

| 구성 요소 | 설명 |
|----------|------|
| FastAPI | Python 웹 프레임워크 (Hello World API) |
| EKS | AWS 관리형 Kubernetes |
| ECR | Docker 이미지 저장소 |
| ALB | Application Load Balancer (외부 트래픽) |
| ArgoCD | GitOps 기반 CD 도구 |
| Jaeger | 분산 트레이싱 UI |
| OpenTelemetry | 트레이스 수집 SDK |

## 프로젝트 구조

```
.
├── app/
│   ├── main.py              # FastAPI 앱 (OpenTelemetry 포함)
│   └── requirements.txt
├── Dockerfile
├── k8s/
│   ├── namespace.yaml
│   ├── deployment.yaml
│   ├── service.yaml
│   └── ingress.yaml
├── argocd/
│   └── application.yaml
├── jaeger/
│   └── jaeger-all-in-one.yaml
├── scripts/
│   ├── create-cluster.sh
│   ├── install-alb-controller.sh
│   ├── install-argocd.sh
│   ├── install-jaeger.sh
│   └── cleanup.sh
└── .github/workflows/
    └── ci.yaml
```

## 실습 순서

### 1. EKS 클러스터 생성
```bash
eksctl create cluster --name otel-lab --region ap-northeast-2 \
  --nodegroup-name ng-spot --node-type t3.small \
  --nodes 2 --spot --managed
```

### 2. ECR 리포지토리 생성
```bash
aws ecr create-repository --repository-name otel-lab --region ap-northeast-2
```

### 3. Docker 이미지 빌드 및 푸시 (EC2에서)
```bash
aws ecr get-login-password --region ap-northeast-2 | \
  docker login --username AWS --password-stdin <ACCOUNT_ID>.dkr.ecr.ap-northeast-2.amazonaws.com

docker build -t otel-lab .
docker tag otel-lab:latest <ACCOUNT_ID>.dkr.ecr.ap-northeast-2.amazonaws.com/otel-lab:latest
docker push <ACCOUNT_ID>.dkr.ecr.ap-northeast-2.amazonaws.com/otel-lab:latest
```

### 4. ALB Controller 설치
```bash
eksctl utils associate-iam-oidc-provider --cluster otel-lab --approve
helm repo add eks https://aws.github.io/eks-charts
helm install aws-load-balancer-controller eks/aws-load-balancer-controller \
  -n kube-system --set clusterName=otel-lab
```

### 5. ArgoCD 설치
```bash
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
```

### 6. Jaeger 설치
```bash
kubectl create namespace otel-lab
kubectl apply -f jaeger/jaeger-all-in-one.yaml
```

### 7. 앱 배포
```bash
kubectl apply -f k8s/
```

## 접속 방법

### FastAPI 앱 (외부)
```bash
kubectl get ingress -n otel-lab
# ADDRESS 컬럼의 URL로 접속
curl http://<ALB_URL>
curl http://<ALB_URL>/health
```

### Jaeger UI (포트포워딩)
```bash
kubectl port-forward svc/jaeger-query -n otel-lab 16686:16686
# 브라우저에서 http://localhost:16686
```

### ArgoCD UI (포트포워딩)
```bash
kubectl port-forward svc/argocd-server -n argocd 8080:443
# 브라우저에서 https://localhost:8080
# 비밀번호: kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d
```

## 트레이싱 확인

1. FastAPI 앱에 요청 보내기
2. Jaeger UI에서 Service → `fastapi-app` 선택
3. "Find Traces" 클릭
4. 요청별 트레이스 확인

## 리소스 정리 (비용 절감)

```bash
# EKS 클러스터 삭제 (모든 리소스 포함)
eksctl delete cluster --name otel-lab --region ap-northeast-2

# ECR 리포지토리 삭제
aws ecr delete-repository --repository-name otel-lab --region ap-northeast-2 --force

# EC2 인스턴스 삭제 (Docker 빌드용)
aws ec2 terminate-instances --instance-ids <INSTANCE_ID> --region ap-northeast-2

# IAM 리소스 정리
aws iam delete-instance-profile --instance-profile-name otel-lab-ec2-profile
aws iam remove-role-from-instance-profile --instance-profile-name otel-lab-ec2-profile --role-name otel-lab-ec2-role
aws iam detach-role-policy --role-name otel-lab-ec2-role --policy-arn arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryFullAccess
aws iam delete-role --role-name otel-lab-ec2-role
aws ec2 delete-key-pair --key-name otel-lab-key --region ap-northeast-2
```

## 예상 비용

| 항목 | 시간당 비용 |
|------|------------|
| EKS Control Plane | $0.10 |
| EC2 t3.small x2 (Spot) | ~$0.02 |
| ALB | ~$0.02 |
| **합계** | **~$0.14/시간** |

⚠️ 실습 후 반드시 리소스 정리!

## 배운 것

- EKS 클러스터 생성 (eksctl)
- ECR에 Docker 이미지 푸시
- ALB Ingress Controller 설정
- ArgoCD로 GitOps 배포
- OpenTelemetry로 트레이스 수집
- Jaeger로 트레이스 시각화


## Q&A (실습 중 궁금했던 것들)

### Q1. eksctl vs Terraform 차이가 뭐야?

| 구분 | eksctl | Terraform |
|------|--------|-----------|
| 목적 | EKS 전용 도구 | 범용 IaC (모든 클라우드/리소스) |
| 내부 동작 | CloudFormation 스택 생성 | AWS API 직접 호출 |
| 학습 곡선 | 낮음 (CLI 한 줄) | 높음 (HCL 문법 학습 필요) |
| 유연성 | EKS에 최적화, 제한적 | 모든 AWS 리소스 세밀하게 제어 |
| 상태 관리 | CloudFormation이 관리 | terraform.tfstate 파일 |
| 적합한 상황 | 빠른 EKS 실습/테스트 | 프로덕션, 복잡한 인프라 |

**결론:** 실습은 eksctl, 프로덕션은 Terraform 추천

### Q2. Terraform은 더 세밀한 제어를 위해 쓰는 거야?

맞아요! 그리고 몇 가지 더:
- **멀티 클라우드** - AWS, GCP, Azure 다 같은 문법으로 관리
- **인프라 전체 관리** - EKS뿐 아니라 RDS, S3, Lambda 등 모든 리소스를 한 곳에서
- **코드 리뷰** - PR로 인프라 변경사항 검토 가능
- **상태 추적** - 뭐가 만들어졌고 뭐가 바뀌었는지 정확히 알 수 있음

### Q3. Docker를 쓰려면 왜 가상 환경이 필요해?

Docker 자체는 가상 환경이 필요 없어요. 근데 **Windows에서** Docker를 쓰려면 Docker Desktop이 필요한데, Docker Desktop이 내부적으로 Linux VM을 돌려요.

**이유:**
- Docker는 Linux 커널 기능(cgroups, namespaces)을 사용
- Windows 커널은 이걸 네이티브로 지원 안 함
- 그래서 Docker Desktop이 WSL2나 Hyper-V로 Linux VM을 띄워서 그 안에서 Docker 데몬 실행

| 환경 | Docker 사용 방식 |
|------|-----------------|
| Linux (EC2) | 네이티브 실행 |
| Windows | Docker Desktop (내부 Linux VM) |
| Mac | Docker Desktop (내부 Linux VM) |

### Q4. ALB Controller가 있어야 ALB가 깔리는 이유는?

Kubernetes의 Ingress 리소스는 "나 외부 트래픽 받고 싶어"라는 **선언**일 뿐이에요. 실제로 AWS에 ALB를 만들어주는 건 별도 컨트롤러가 해야 해요.

```
Ingress YAML 작성 → ALB Controller가 감지 → AWS API 호출 → 실제 ALB 생성
```

Controller 없으면 Ingress 만들어도 아무 일도 안 일어나요.

### Q5. ALB vs NLB 차이가 뭐야?

| 구분 | ALB (Application) | NLB (Network) |
|------|-------------------|---------------|
| OSI 계층 | L7 (HTTP/HTTPS) | L4 (TCP/UDP) |
| 라우팅 | URL 경로, 호스트 기반 | IP, 포트 기반 |
| 속도 | 상대적으로 느림 | 초고속, 저지연 |
| 용도 | 웹 앱, API | 게임서버, IoT, gRPC |

**언제 뭘 쓰나:**
- **ALB**: `/api`는 백엔드로, `/`는 프론트로 보내고 싶을 때
- **NLB**: 단순히 빠르게 TCP 연결만 필요할 때

### Q6. ALB 깔아놓고 왜 Jaeger는 포트포워딩으로 열어?

**보안 때문이에요.**

| 서비스 | 노출 방식 | 이유 |
|--------|----------|------|
| FastAPI 앱 | ALB (외부 공개) | 사용자가 접근해야 하는 서비스 |
| Jaeger UI | 포트포워딩 (내부) | 관리/모니터링 도구 - 외부 노출 위험 |
| ArgoCD UI | 포트포워딩 (내부) | 배포 관리 도구 - 외부 노출 위험 |

Jaeger/ArgoCD를 ALB로 열면 누구나 트레이스 데이터 보고, 배포 조작 가능해서 위험해요.

**실무에서는:**
- VPN 통해서만 접근
- 또는 인증 붙여서 ALB로 노출 (Cognito, OAuth 등)
