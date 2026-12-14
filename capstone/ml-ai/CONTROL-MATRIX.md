# ML Ticket Helper: Control Matrix

Made by Abdimajid.

Each control says what it protects against, where it lives in the repo, and how to check it.

| # | Control | Type | Protects against | Where | How to verify |
|---|---------|------|------------------|-------|---------------|
| 1 | Answers are marked `advisory: true`; a person makes the final call | Process | A wrong prediction being acted on automatically | `service/app.py` | POST `/predict` and check `advisory` |
| 2 | Empty or missing title is rejected with HTTP 400 | Input validation | Bad input crashing the service | `service/app.py` | QA test 6 |
| 3 | Dataset rebuilds from a fixed seed (4031) | Integrity | Training data being changed without anyone noticing | `generate.py`, CI step | Two `sha256sum` runs match (QA test 1) |
| 4 | CI fails if severity accuracy drops below 0.80 | Quality gate | Shipping a model that got worse | `train.py`, `.github/workflows/ml-ai.yml` | CI run log |
| 5 | Model compared against a "most common answer" baseline | Quality | A model that only looks good | `metrics.json` | 0.966 vs 0.533 severity |
| 6 | NetworkPolicy lets only `app: web` pods reach the model on TCP 5001 | Network segmentation | Other pods calling or probing the model | `week-5/ml-infer.tf` | `evidence/blocked.txt` (wget times out) |
| 7 | Container runs as non-root user 10001 | Least privilege | A break-in getting root inside the container | `service/Dockerfile`, `week-5/ml-infer.tf` | `kubectl describe pod -l app=ml-infer` |
| 8 | All Linux capabilities dropped, no privilege escalation | Least privilege | Escaping the container | `week-5/ml-infer.tf` | Pod spec in `evidence/limits.txt` |
| 9 | Memory limit 256Mi, request 128Mi; CPU limit 500m | Availability | One pod starving the VM | `week-5/ml-infer.tf` | `evidence/limits.txt` |
| 10 | Readiness probe on `/health` | Availability | Traffic going to a pod that isn't ready | `week-5/ml-infer.tf` | `kubectl get pods` shows `1/1` |
| 11 | CI checks image size is under 600 MB | Supply chain | Bloated images with extra attack surface | `.github/workflows/ml-ai.yml` | `evidence/image-size.txt` |
| 12 | CI checks every answer comes back in under 500 ms | Performance | A slow service blocking the Support Desk | `.github/workflows/ml-ai.yml` | `evidence/timing.txt` |
| 13 | Python package versions pinned exactly | Supply chain | A surprise package update breaking or poisoning the build | `requirements.txt` | Read the file |
| 14 | GitHub Actions pinned to a commit SHA, read-only token, no saved credentials | Supply chain | A hijacked action or a leaked token | `.github/workflows/ml-ai.yml` | Read the workflow |
| 15 | Infrastructure defined as code (OpenTofu) | Change control | Hand-made changes nobody can review | `week-5/*.tf` | `tofu plan` shows no drift |
| 16 | Deploy only after the gate passes; blocks plans that delete things | Change control | Untested or destructive changes reaching the cluster | `week-7/deploy.sh` | `~/deploy.log` |
| 17 | Secrets kept out of git (`terraform.tfvars` ignored, random values on a new VM) | Secrets management | Database password or Flask key leaking | `week-5/terraform.tfvars.example`, `vm/run-all.sh` | `git ls-files` has no `terraform.tfvars` |
| 18 | Evidence collected by one repeatable script | Audit | Claims nobody can check | `scripts/evidence.sh` | Re-run it; files land in `evidence/` |
| 19 | Low-confidence answers flagged for a person (under 70%) | Process | Trusting a guess on unfamiliar wording | `app/index.html` | Try "Tag printer fried everywhere" |
| 20 | Fresh-VM rebuild script and gap log | Recovery | Losing the environment with no way back | `vm/make-vm.sh`, `REBUILD-GAPS.md` | Rebuild on a new VM |
