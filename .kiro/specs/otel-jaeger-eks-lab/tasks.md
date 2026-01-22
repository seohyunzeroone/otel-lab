# 구현 태스크

## 1. FastAPI 앱 생성
- [x] 1.1 `app/` 디렉토리 생성 및 `requirements.txt` 작성
- [x] 1.2 `app/main.py` FastAPI 앱 작성 (Hello World + Health)
- [x] 1.3 `Dockerfile` 작성

## 2. Kubernetes Manifests 작성
- [x] 2.1 `k8s/namespace.yaml` 작성
- [x] 2.2 `k8s/deployment.yaml` 작성
- [x] 2.3 `k8s/service.yaml` 작성
- [x] 2.4 `k8s/ingress.yaml` 작성 (ALB Ingress Controller)

## 3. EKS 클러스터 설정
- [x] 3.1 `scripts/create-cluster.sh` 작성 (eksctl)
- [x] 3.2 EKS 클러스터 생성 실행
- [x] 3.3 `scripts/install-alb-controller.sh` 작성

## 4. ECR 설정
- [x] 4.1 ECR 리포지토리 생성
- [x] 4.2 Docker 이미지 빌드 및 푸시 테스트

## 5. GitHub Actions CI 설정
- [x] 5.1 `.github/workflows/ci.yaml` 작성
- [ ] 5.2 GitHub Secrets 설정 안내 (AWS credentials)

## 6. ArgoCD 설치 및 설정
- [x] 6.1 `scripts/install-argocd.sh` 작성
- [x] 6.2 ArgoCD 설치 실행
- [x] 6.3 `argocd/application.yaml` 작성
- [ ] 6.4 ArgoCD Application 배포

## 7. Jaeger 설치
- [x] 7.1 `jaeger/jaeger-all-in-one.yaml` 작성
- [x] 7.2 `scripts/install-jaeger.sh` 작성
- [x] 7.3 Jaeger 설치 실행

## 8. OpenTelemetry 연동
- [x] 8.1 `app/main.py`에 OpenTelemetry 설정 추가
- [x] 8.2 `requirements.txt`에 OpenTelemetry 패키지 추가
- [ ] 8.3 Docker 이미지 재빌드 및 배포
- [ ] 8.4 트레이싱 동작 확인

## 9. 정리 스크립트
- [x] 9.1 `scripts/cleanup.sh` 작성 (비용 절감용)

## 10. 최종 검증
- [ ] 10.1 전체 파이프라인 테스트 (코드 푸시 → 자동 배포)
- [ ] 10.2 Jaeger UI에서 트레이스 확인
