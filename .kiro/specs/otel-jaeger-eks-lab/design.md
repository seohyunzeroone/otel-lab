# OpenTelemetry + Jaeger EKS 실습 - 설계 문서

## 아키텍처 개요

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   GitHub    │────▶│   GitHub    │────▶│    ECR      │
│   (Code)    │     │   Actions   │     │  (Images)   │
└─────────────┘     └─────────────┘     └──────┬──────┘
                                               │
                    ┌──────────────────────────┘
                    ▼
┌─────────────────────────────────────────────────────┐
│                    EKS Cluster                       │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  │
│  │   ArgoCD    │  │  FastAPI    │  │   Jaeger    │  │
│  │             │──│    App      │──│             │  │
│  └─────────────┘  └─────────────┘  └─────────────┘  │
│                          │                          │
│                   OpenTelemetry                     │
└─────────────────────────────────────────────────────┘
```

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
│   ├── create-cluster.sh    # EKS 클러스터 생성
│   ├── install-argocd.sh    # ArgoCD 설치
│   ├── install-jaeger.sh    # Jaeger 설치
│   └── cleanup.sh           # 리소스 정리 (비용 절감)
└── .github/
    └── workflows/
        └── ci.yaml          # GitHub Actions
```

## 컴포넌트 설계

### 1. FastAPI 앱 (app/main.py)
```python
# 최소한의 코드 (~15줄)
from fastapi import FastAPI
from opentelemetry.instrumentation.fastapi import FastAPIInstrumentor

app = FastAPI()

@app.get("/")
def root():
    return {"message": "Hello World"}

@app.get("/health")
def health():
    return {"status": "ok"}

FastAPIInstrumentor.instrument_app(app)
```

### 2. EKS 클러스터 (비용 최적화)
```yaml
# eksctl 설정
apiVersion: eksctl.io/v1alpha5
kind: ClusterConfig
metadata:
  name: otel-lab
  region: ap-northeast-2
nodeGroups:
  - name: ng-spot
    instanceType: t3.small
    desiredCapacity: 2
    spot: true  # Spot 인스턴스로 비용 절감
```

### 3. Jaeger (All-in-One)
- 실습용으로 all-in-one 배포 (메모리 스토리지)
- 프로덕션에서는 Elasticsearch 백엔드 필요하지만 실습에선 불필요

### 4. OpenTelemetry 설정
- `opentelemetry-instrumentation-fastapi`: 자동 계측
- `opentelemetry-exporter-jaeger`: Jaeger로 트레이스 전송
- OTLP 프로토콜 사용

### 5. CI/CD 흐름
1. **CI (GitHub Actions)**:
   - 코드 푸시 → Docker 빌드 → ECR 푸시
   - 이미지 태그: `${{ github.sha }}`

2. **CD (ArgoCD)**:
   - ECR 이미지 변경 감지
   - K8s manifest 자동 동기화

## 비용 최적화 전략
| 항목 | 선택 | 예상 비용 |
|------|------|----------|
| EKS Control Plane | 기본 | $0.10/hr (~$72/월) |
| EC2 (t3.small x2 Spot) | Spot | ~$0.01/hr x2 (~$15/월) |
| ECR | 500MB 이하 | 무료 |
| ALB | 1개 | ~$16/월 |
| **총 예상** | | **~$100/월** |

⚠️ **실습 후 반드시 `cleanup.sh` 실행하여 리소스 삭제!**

## 테스트 프레임워크
- pytest (단위 테스트)
- 실습용이므로 최소한의 테스트만 작성

## Correctness Properties
1. **API 응답 검증**: `/` 엔드포인트는 항상 200 OK와 JSON 응답 반환
2. **헬스체크 가용성**: `/health`는 항상 `{"status": "ok"}` 반환
3. **트레이스 생성**: API 호출 시 Jaeger에 트레이스가 생성됨
