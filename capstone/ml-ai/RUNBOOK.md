# ML Ticket Helper: Runbook

Made by Abdimajid.

Run every command from the repo root on the Ubuntu VM.

## 0. Build a fresh VM (on the Mac)

In Terminal on the Mac, with VirtualBox installed:

```bash
bash capstone/ml-ai/vm/make-vm.sh
```

It downloads Ubuntu 26.04 (arm64), asks for the password for the `abdimajid716` user, and starts `inet4031-vm2`. On first boot, cloud-init installs Docker, k3s, Helm, OpenTofu and gh, and clones this repo into `~/inet4031-abdimajid`. Setup is done when `~/SETUP-DONE` exists. SSH in with `ssh -p 2222 abdimajid716@127.0.0.1`, then run `gh auth login` and continue with step 1.

The web app and database (Weeks 4–7) need to be running too, because the timing test runs from the web pod. On a fresh VM, follow "Rebuild on a fresh VM" in `week-7/README.md` first.

## 1. One-time setup

```bash
sudo apt-get install -y python3 python3-venv curl jq
python3 -m venv ~/ml-ai-venv
~/ml-ai-venv/bin/pip install --upgrade pip
~/ml-ai-venv/bin/pip install --no-cache-dir -r capstone/ml-ai/requirements.txt
```

## 2. Environment checkpoint

```bash
./capstone/ml-ai/scripts/checkpoint.sh
./capstone/ml-ai/scripts/tool-versions.sh
```

## 3. Data and model

```bash
cd capstone/ml-ai
~/ml-ai-venv/bin/python generate.py
sha256sum data/incidents.csv
~/ml-ai-venv/bin/python train.py
cd ../..
```

## 4. Image (import it before the deploy)

```bash
./capstone/ml-ai/scripts/build-image.sh v1
```

## 5. Deploy

Merge the pull request, then run:

```bash
./week-7/deploy.sh
kubectl get pods -l app=ml-infer
```

## 6. Test by hand

Terminal 1:

```bash
kubectl port-forward --address 0.0.0.0 service/ml-infer 9290:5001
```

Terminal 2:

```bash
curl -s -X POST localhost:9290/predict -H 'Content-Type: application/json' \
  -d '{"title":"Label printer jammed at every depot"}' | jq
curl -s -o /dev/null -w "%{time_total}\n" -X POST localhost:9290/predict \
  -H 'Content-Type: application/json' -d '{"title":"wifi is down at Depot 3"}'
```

## 7. Evidence

```bash
./capstone/ml-ai/scripts/evidence.sh
```

This writes `reproducible.txt`, `limits.txt`, `timing.txt` and `blocked.txt` into `evidence/`. `build-image.sh` writes `image-size.txt`.

## Recover

| Problem | Fix |
|---|---|
| Pod shows `ErrImageNeverPull` or `ErrImagePull` | Run step 4 again. The image has to be imported into k3s. |
| Pod is `OOMKilled` | `kubectl describe pod -l app=ml-infer`, then raise the limit in `week-5/ml-infer.tf` (stay under 512Mi total) |
| Model will not load | Retrain with the same `requirements.txt`, then build a new tag (`v2`) and update the image in `week-5/ml-infer.tf` |
| Stale port-forward | `pkill -u $USER -f "kubectl port-forward"` |
