#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
TAG="${1:-v1}"
mkdir -p evidence
docker build -t "ml-ai-infer:$TAG" service
docker save "ml-ai-infer:$TAG" -o /tmp/infer.tar
sudo k3s ctr images import /tmp/infer.tar
rm -f /tmp/infer.tar
{
  echo "$ docker image ls ml-ai-infer:$TAG"; docker image ls "ml-ai-infer:$TAG"
  echo; echo "$ sudo k3s crictl images | grep ml-ai-infer"; sudo k3s crictl images | grep ml-ai-infer
} | tee evidence/image-size.txt
