# Deployment Plan (Scale to Millions)

## Environments
- dev, staging, prod with isolated cloud resources.

## Runtime
- Kubernetes (EKS/GKE/AKS)
- Services packaged as Docker images.
- HPA autoscaling based on CPU + queue lag.

## Core managed services
- PostgreSQL managed cluster (primary + read replicas).
- Redis cluster (cache + short-lived sessions).
- Kafka/SQS for event pipeline.
- Object storage for logs, exports, and model artifacts.

## CI/CD
- GitHub Actions:
  - Lint + tests
  - Build images
  - Security scan (SAST + dependency scan)
  - Deploy via Helm/ArgoCD

## Observability
- OpenTelemetry instrumentation.
- Prometheus + Grafana dashboards.
- Centralized logs (ELK/OpenSearch).
- SLOs: API p95 latency, scrape freshness, notification success rate.

## Cost and scale controls
- Dynamic scrape scheduling by demand score.
- Tiered storage for old price history.
- Read-heavy endpoints served via cache and replicas.
- Regionalized traffic routing with CDN + geo-DNS.

## Global growth improvements
- Locale-based recommendation tuning.
- Marketplace adapter marketplace (plugin SDK).
- Referral loops via deal sharing.
- Premium segmentation (power users + affiliate creators).
