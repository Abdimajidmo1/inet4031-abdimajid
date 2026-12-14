# ML Ticket Helper: Risk Register

Made by Abdimajid.

Scores: Likelihood (L) and Impact (I) from 1 (low) to 5 (high). Risk = L × I. "Before" is with no controls; "After" is with the controls in place. Control numbers match `CONTROL-MATRIX.md`.

| # | Risk | Before (L × I = Risk) | Mitigation (controls) | After (L × I = Risk) | Still open |
|---|------|----------------------|-----------------------|---------------------|------------|
| R1 | Model gives the wrong severity and a real outage gets ignored | 4 × 5 = **20** | Advisory only, low-confidence warning, accuracy gate (1, 4, 19) | 2 × 3 = **6** | Not tested on real tickets |
| R2 | New wording the model has never seen | 5 × 3 = **15** | Confidence score and warning, person reviews (1, 19) | 3 × 2 = **6** | Needs real, varied training data |
| R3 | Any pod in the cluster can call or attack the model | 3 × 4 = **12** | NetworkPolicy allows only web pods (6) | 1 × 4 = **4** | None |
| R4 | A break-in gets root in the container | 2 × 5 = **10** | Non-root user, capabilities dropped, no escalation (7, 8) | 1 × 3 = **3** | None |
| R5 | The model pod uses all the VM's memory and takes down other apps | 3 × 4 = **12** | Memory and CPU limits, readiness probe (9, 10) | 1 × 2 = **2** | None |
| R6 | Training data changes quietly and the model drifts | 3 × 4 = **12** | Fixed seed, hash check in CI, accuracy gate (3, 4) | 1 × 3 = **3** | None |
| R7 | A bad package or GitHub Action gets into the build | 3 × 5 = **15** | Pinned versions, SHA-pinned actions, read-only token, image size check (11, 13, 14) | 2 × 4 = **8** | No dependency or image vulnerability scan yet |
| R8 | Database password or Flask key leaks into git | 3 × 5 = **15** | tfvars kept out of git, random secrets on new VMs (17) | 1 × 5 = **5** | Secrets are Kubernetes Secrets, not encrypted at rest |
| R9 | An untested or destructive change reaches the cluster | 3 × 4 = **12** | IaC, CI gate, deploy blocks delete/replace plans (15, 16) | 1 × 3 = **3** | No person approves `tofu apply` |
| R10 | Slow answers hold up the Support Desk | 2 × 3 = **6** | 500 ms check in CI and in evidence (12) | 1 × 2 = **2** | None |
| R11 | The VM dies and the project can't be rebuilt | 3 × 4 = **12** | Rebuild scripts, runbook, gap log (20) | 2 × 2 = **4** | Postgres crash recovery fails on kernel 7.0 (see `REBUILD-GAPS.md`) |
| R12 | Can't prove the controls work | 3 × 3 = **9** | Evidence script and QA report (18) | 1 × 2 = **2** | None |

**Total risk score:** 150 before, 48 after.

## Next steps

- Add dependency and image scanning (pip-audit, Trivy) and an SBOM to CI. This closes R7.
- Train on real ticket titles. This lowers R1 and R2.
