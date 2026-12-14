#!/usr/bin/env bash
# Made by Abdimajid. Hands-free demo for recording: types each command,
# runs it, and pauses so a voice-over can be added afterwards.
# Run from the Mac: ssh -t -p 2222 abdimajid716@127.0.0.1 'bash ~/inet4031-abdimajid/capstone/ml-ai/scripts/demo.sh'
export PATH="/usr/local/bin:/usr/bin:/bin:$PATH"
export KUBECONFIG="$HOME/.kube/config"
cd "$HOME/inet4031-abdimajid/capstone/ml-ai"
pkill -u "$USER" -f "kubectl port-forward" 2>/dev/null
kubectl port-forward service/ml-infer 9290:5001 >/dev/null 2>&1 &
PF=$!
sleep 2

G='\033[1;32m'; Y='\033[1;33m'; N='\033[0m'
title() { echo; echo -e "${Y}── $1 ──${N}"; sleep 1.5; }
run() {
  printf "${G}\$${N} "
  for ((i=0; i<${#1}; i++)); do printf '%s' "${1:i:1}"; sleep 0.03; done
  echo; sleep 0.6
  bash -c "$1"
  sleep "${2:-6}"
}
P='-X POST localhost:9290/predict -H "Content-Type: application/json"'

clear
echo -e "${Y}ML Ticket Helper · INET 4031 Capstone · Abdimajid Mohamed${N}"
sleep 4

title "1. The VM and the cluster"
run "hostnamectl | grep -E 'hostname|Operating'" 4
run "kubectl get nodes" 6

title "2. The model service on Kubernetes"
run "kubectl get pods,svc -l app=ml-infer" 8

title "3. The training data (rebuilds the same every time)"
run "head -4 data/incidents.csv" 5
run "~/ml-ai-venv/bin/python generate.py && sha256sum data/incidents.csv" 3
run "~/ml-ai-venv/bin/python generate.py && sha256sum data/incidents.csv" 6

title "4. How accurate it is"
run "cat metrics.json" 10

title "5. Live predictions"
run "curl -s $P -d '{\"title\":\"Label printer jammed at every depot\"}' | jq" 8
run "curl -s $P -d '{\"title\":\"Handheld scanner at Depot 4 will not sync\"}' | jq" 8
run "curl -s -o /dev/null -w 'empty title -> HTTP %{http_code}\n' $P -d '{}'" 6

title "6. Where it gets it wrong"
run "curl -s $P -d '{\"title\":\"Tag printer fried everywhere\"}' | jq" 12

title "7. Security"
run "kubectl get networkpolicy ml-infer-clients" 6
run "kubectl get deploy ml-infer -o jsonpath='{.spec.template.spec.containers[0].resources}{\"\n\"}{.spec.template.spec.securityContext}{\"\n\"}'" 10

echo; echo -e "${Y}── Demo complete ──${N}"
kill "$PF" 2>/dev/null
