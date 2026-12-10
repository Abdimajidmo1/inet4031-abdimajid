#!/usr/bin/env bash
set -u
cd "$(dirname "$0")/.."
mkdir -p evidence
IP="$(kubectl get service ml-infer -o jsonpath='{.spec.clusterIP}')"

{
  echo "$ python3 generate.py (twice) and sha256sum"
  ~/ml-ai-venv/bin/python generate.py; sha256sum data/incidents.csv
  ~/ml-ai-venv/bin/python generate.py; sha256sum data/incidents.csv
} 2>&1 | tee evidence/reproducible.txt

{
  echo "$ kubectl describe pod -l app=ml-infer"; kubectl describe pod -l app=ml-infer
  echo; echo "$ kubectl get deploy -o custom-columns=NAME:.metadata.name,MEM_LIMIT:.spec.template.spec.containers[*].resources.limits.memory"
  kubectl get deploy -o custom-columns=NAME:.metadata.name,MEM_LIMIT:.spec.template.spec.containers[*].resources.limits.memory
  echo; echo "$ free -h"; free -h
} 2>&1 | tee evidence/limits.txt

kubectl exec -i deploy/web -- python - "$IP" <<'PY' 2>&1 | tee evidence/timing.txt
import json, sys, time, urllib.request
url = f"http://{sys.argv[1]}:5001/predict"
body = json.dumps({"title": "Handheld scanner at Depot 4 will not sync"}).encode()
print(f"POST {url} from the web pod")
for i in range(5):
    start = time.time()
    req = urllib.request.Request(url, data=body, headers={"Content-Type": "application/json"})
    reply = urllib.request.urlopen(req, timeout=5).read().decode()
    print(f"run {i + 1}: {(time.time() - start) * 1000:.1f} ms {reply}")
PY

kubectl apply -f k8s/blocked-client.yaml
kubectl wait --for=condition=Ready pod/blocked-client --timeout=60s
{
  echo "$ kubectl exec blocked-client -- wget -T 5 -qO- http://$IP:5001/health"
  kubectl exec blocked-client -- wget -T 5 -qO- "http://$IP:5001/health"
  echo "exit code: $? (non-zero means blocked, which is expected)"
} 2>&1 | tee evidence/blocked.txt
kubectl delete pod blocked-client
