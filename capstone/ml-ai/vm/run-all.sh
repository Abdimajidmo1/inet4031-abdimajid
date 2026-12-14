#!/usr/bin/env bash
# Made by Abdimajid. Runs the whole capstone on a fresh inet4031-vm2, start to
# finish, then does a practice run of the demo commands. Run it on the VM:
#   nohup bash run-all.sh > ~/run-all.log 2>&1 &
#   tail -f ~/run-all.log
set -eu
export PATH="/usr/local/bin:/usr/bin:/bin:$PATH"
export KUBECONFIG="$HOME/.kube/config"
REPO="$HOME/inet4031-abdimajid"
step() { echo; echo "===== $(date '+%H:%M:%S') $* ====="; }
trap 'echo; echo "!!!!! FAILED during the step above. Send Claude the last 30 lines of ~/run-all.log."' ERR

# The ML Dockerfile uses COPY --chmod, which needs BuildKit (the buildx plugin).
if ! docker buildx version >/dev/null 2>&1 && ! sudo docker buildx version >/dev/null 2>&1; then
  sudo apt-get install -y docker-buildx
fi
export DOCKER_BUILDKIT=1

# Docker may need sudo until the docker group takes effect for this login.
if ! docker info >/dev/null 2>&1; then
  docker() { sudo docker "$@"; }
  export -f docker
fi

step "1/9 waiting for first-boot setup (k3s, Docker, Helm, OpenTofu)"
until [ -f "$HOME/SETUP-DONE" ]; do sleep 15; done
until kubectl get nodes 2>/dev/null | grep -q ' Ready'; do sleep 10; done
kubectl get nodes

step "2/9 getting the capstone branch"
[ -d "$REPO/.git" ] || git clone https://github.com/Abdimajidmo1/inet4031-abdimajid.git "$REPO"
cd "$REPO"
git fetch origin ml-ai-capstone
git checkout -B ml-ai-capstone origin/ml-ai-capstone

step "3/9 creating week-5/terraform.tfvars with fresh random values"
if [ ! -f week-5/terraform.tfvars ]; then
  umask 077
  cat > week-5/terraform.tfvars <<EOF
postgres_user     = "tracker"
postgres_password = "$(openssl rand -hex 16)"
postgres_db       = "incidents"
flask_secret_key  = "$(openssl rand -hex 24)"
EOF
  umask 022
fi

step "4/9 building the web app image (week-4-web:v2) and importing it into k3s"
docker build -t week-4-web:v2 week-4/app
docker save week-4-web:v2 -o /tmp/web.tar
sudo k3s ctr images import /tmp/web.tar
rm -f /tmp/web.tar

step "5/9 Python setup, dataset and model"
python3 -m venv ~/ml-ai-venv
~/ml-ai-venv/bin/pip install --quiet --upgrade pip
~/ml-ai-venv/bin/pip install --quiet --no-cache-dir -r capstone/ml-ai/requirements.txt
cd capstone/ml-ai
~/ml-ai-venv/bin/python generate.py
sha256sum data/incidents.csv
~/ml-ai-venv/bin/python train.py
cd "$REPO"

step "6/9 building the ML image and importing it into k3s"
./capstone/ml-ai/scripts/build-image.sh v1

step "7/9 deploying web, db and ml-infer with OpenTofu"
cd week-5
tofu init -input=false
tofu apply -input=false -auto-approve
cd "$REPO"
kubectl rollout status deploy/db --timeout=300s
kubectl rollout status deploy/web --timeout=300s
kubectl rollout status deploy/ml-infer --timeout=300s
kubectl get pods,svc

step "8/9 collecting evidence"
./capstone/ml-ai/scripts/evidence.sh

step "9/9 practice run of the demo"
cd capstone/ml-ai
pkill -u "$USER" -f "kubectl port-forward" || true
kubectl port-forward service/ml-infer 9290:5001 >/dev/null 2>&1 &
sleep 3
post() { curl -s -X POST localhost:9290/predict -H 'Content-Type: application/json' -d "$1"; echo; }
{
  echo "--- metrics.json"; cat metrics.json
  echo "--- predictions"
  post '{"title":"Label printer jammed at every depot"}'
  post '{"title":"Handheld scanner at Depot 4 will not sync"}'
  post '{"title":"Tag printer fried everywhere"}'
  curl -s -o /dev/null -w "empty title -> HTTP %{http_code}\n" -X POST localhost:9290/predict \
    -H 'Content-Type: application/json' -d '{}'
  echo "--- network policy"; kubectl get networkpolicy ml-infer-clients
  echo "--- evidence files"; ls evidence
} 2>&1 | tee evidence/demo-practice.txt

echo
echo "===== $(date '+%H:%M:%S') ALL DONE. The VM is ready to record. ====="
echo "The port-forward on 9290 is already running for the demo."
