# OpenTelemetry + Jaeger EKS 실습 프로젝트 요구사항

## 개요
간단한 FastAPI 앱을 EKS에 배포하고, OpenTelemetry + Jaeger로 분산 트레이싱을 실습하는 프로젝트

## 사용자 스토리

### 1. FastAPI 실습 앱
#### 1.1 간단한 API 엔드포인트
- **As a** 개발자
- **I want** 최소한의 FastAPI 앱
- **So that** 트레이싱 실습에 집중할 수 있다

**Acceptance Criteria:**
- [ ] GET `/` 엔드포인트가 "Hello World" 반환
- [ ] GET `/health` 헬스체크 엔드포인트 존재
- [ ] 코드가 20줄 이내로 간단함

### 2. 컨테이너화
#### 2.1 Docker 이미지
- **As a** 개발자
- **I want** 앱을 컨테이너로 패키징
- **So that** EKS에 배포할 수 있다

**Acceptance Criteria:**
- [ ] Dockerfile 작성
- [ ] ECR에 이미지 푸시 가능

#### 2.2 Kubernetes Manifests
- **As a** 개발자
- **I want** K8s 배포 파일들
- **So that** EKS에 앱을 배포할 수 있다

**Acceptance Criteria:**
- [ ] deployment.yaml 작성
- [ ] service.yaml 작성
- [ ] ingress.yaml 작성 (ALB Ingress Controller 사용)
- [ ] namespace.yaml 작성

### 3. EKS 클러스터
#### 3.1 클러스터 생성
- **As a** 개발자
- **I want** EKS 클러스터 생성
- **So that** 앱을 Kubernetes에 배포할 수 있다

**Acceptance Criteria:**
- [ ] eksctl로 클러스터 생성 스크립트/명령어 제공
- [ ] 최소 노드 구성 (비용 절감)

### 4. CI/CD 파이프라인
#### 4.1 GitHub Actions CI
- **As a** 개발자
- **I want** 코드 푸시 시 자동 빌드
- **So that** 이미지가 자동으로 ECR에 푸시된다

**Acceptance Criteria:**
- [ ] GitHub Actions workflow 파일 작성
- [ ] ECR 로그인 및 이미지 푸시 자동화

#### 4.2 ArgoCD CD
- **As a** 개발자
- **I want** ArgoCD로 GitOps 배포
- **So that** manifest 변경 시 자동 배포된다

**Acceptance Criteria:**
- [ ] ArgoCD 설치 스크립트 제공
- [ ] Application manifest 작성

### 5. Observability
#### 5.1 Jaeger 설치
- **As a** 개발자
- **I want** Jaeger를 EKS에 설치
- **So that** 트레이스를 수집하고 조회할 수 있다

**Acceptance Criteria:**
- [ ] Jaeger all-in-one 배포 (실습용)
- [ ] Jaeger UI 접근 가능

#### 5.2 OpenTelemetry 연동
- **As a** 개발자
- **I want** FastAPI 앱에 OpenTelemetry 추가
- **So that** 요청 트레이스가 Jaeger에 전송된다

**Acceptance Criteria:**
- [ ] OpenTelemetry SDK 설치
- [ ] Jaeger exporter 설정
- [ ] API 호출 시 트레이스 생성 확인

## 기술 스택
- Python 3.11+
- FastAPI
- Docker
- AWS EKS (eksctl)
- AWS ECR
- GitHub Actions
- ArgoCD
- OpenTelemetry Python SDK
- Jaeger

## 제약사항
- 실습용이므로 최대한 간단하게 구성
- **비용 최소화 필수**: 
  - EKS 노드: t3.small 또는 t3.micro 1~2개
  - Spot 인스턴스 사용 권장
  - 실습 후 리소스 삭제 스크립트 제공
- 프로덕션 수준의 보안/고가용성은 고려하지 않음
