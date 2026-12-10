#!/usr/bin/env bash
set -u
cd "$(dirname "$0")/../../.."
mkdir -p capstone/ml-ai/evidence
{
  echo "$ kubectl get nodes"; kubectl get nodes
  echo; echo "$ kubectl get pods -A"; kubectl get pods -A
  echo; echo "$ kubectl get networkpolicy"; kubectl get networkpolicy
  echo; echo "$ curl -s http://<web clusterIP>:8080/health"
  curl -s "http://$(kubectl get service web -o jsonpath='{.spec.clusterIP}'):8080/health"; echo
  echo; echo "$ ./week-10/sql.sh"; ./week-10/sql.sh
  echo; echo "$ tail -5 ~/deploy.log"; tail -5 ~/deploy.log
  echo; echo "$ free -h"; free -h
} 2>&1 | tee capstone/ml-ai/evidence/checkpoint.txt
