# Chiguru Maternal Platform — Docker Compose & Kubernetes Deployment

## 1. Local / Hackathon Judge Demo (`docker-compose.yml`)

Start the core AI Gateway, Qdrant Hybrid RAG store, and Redis cache from the repository root:

```bash
docker compose up --build
```

When Teammate 1 (`services/hr_anomaly_agent`) and Teammate 3 (`services/care_orchestrator`) services are present locally, start the full 5-service stack with:

```bash
docker compose --profile full up --build
```

Service endpoints:
- `ai-gateway-ops`: `http://localhost:8001/health` (`/api/v1/gateway/*`, `/api/v1/rag/*`, `/api/v1/ocr/*`, `/api/v1/telemetry/*`)
- `care-orchestrator`: `http://localhost:8002/health` (`/api/v1/agents/*`, `/api/v1/bookings/*`)
- `hr-anomaly-agent`: `http://localhost:8003/health` (`/api/v1/hr/*`)
- `qdrant`: `http://localhost:6333`
- `redis`: `localhost:6379`

---

## 2. Production Kubernetes (`deploy/k8s/` — K3s / GKE / EKS)

1. Update secrets in `deploy/k8s/00-namespace-config.yaml` (or replace with SealedSecrets / ExternalSecrets).
2. Apply all manifests in order:

```bash
kubectl apply -f deploy/k8s/
```

3. Verify rollout & autoscalers:

```bash
kubectl get pods,svc,hpa,ingress -n chiguru-clinical
```
