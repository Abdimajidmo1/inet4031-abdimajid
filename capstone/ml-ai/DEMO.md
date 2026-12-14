# ML Ticket Helper: Demo Script

Made by Abdimajid.

A recording plan of about 5–6 minutes. Run every command on the VM from `~/inet4031-abdimajid`. Before you record, finish the runbook once so the pods are already up and nothing has to download while the recording runs.

## Before you hit record

- Make the terminal font large (Cmd + a few times in the VM window), and clear the screen.
- Check that the pod is ready: `kubectl get pods -l app=ml-infer` shows `1/1 Running`.
- Start the port-forward in a second terminal (or with `&`):
  `kubectl port-forward service/ml-infer 9290:5001 >/dev/null &`

## 1. Intro (30 s)

**Say:** "This is my ML ticket helper for INET 4031. A Support Desk agent types a ticket title, and the service suggests a category and a severity. It is advisory only; a person always makes the final call. It runs on k3s inside an Ubuntu VM in VirtualBox."

```bash
hostnamectl | head -3
kubectl get nodes
```

## 2. The data (45 s)

**Say:** "The training data is synthetic. A script makes 6,000 ticket titles from a fixed seed, so anyone can rebuild the exact same file."

```bash
cd capstone/ml-ai
head -4 data/incidents.csv
~/ml-ai-venv/bin/python generate.py && sha256sum data/incidents.csv
~/ml-ai-venv/bin/python generate.py && sha256sum data/incidents.csv
```

**Point out:** both hashes are identical. Five categories, three severities, and 5% label noise added on purpose so the model can't just memorize my rules.

## 3. The model (45 s)

**Say:** "Two small scikit-learn pipelines, TF-IDF into logistic regression, one for category and one for severity. I compare them against a baseline that always guesses the most common answer."

```bash
cat metrics.json
```

**Point out:** severity accuracy 0.966 against a 0.533 baseline, category 0.965 against 0.208.

## 4. Running on Kubernetes (60 s)

**Say:** "The model is packed into a container image, imported into k3s, and deployed with OpenTofu. The pod runs as a non-root user with a 256Mi memory limit."

```bash
kubectl get pods,svc -l app=ml-infer
kubectl get deploy ml-infer -o jsonpath='{.spec.template.spec.containers[0].resources}'; echo
cat evidence/image-size.txt
```

## 5. Live predictions (75 s)

```bash
curl -s -X POST localhost:9290/predict -H 'Content-Type: application/json' \
  -d '{"title":"Label printer jammed at every depot"}' | jq
curl -s -X POST localhost:9290/predict -H 'Content-Type: application/json' \
  -d '{"title":"Handheld scanner at Depot 4 will not sync"}' | jq
curl -s -o /dev/null -w "empty title -> HTTP %{http_code}\n" -X POST localhost:9290/predict \
  -H 'Content-Type: application/json' -d '{}'
```

**Point out:** category, severity, confidence and `advisory: true`; an empty title gets a 400.

**Then show a miss:**

```bash
curl -s -X POST localhost:9290/predict -H 'Content-Type: application/json' \
  -d '{"title":"Tag printer fried everywhere"}' | jq
```

**Say:** "It gets the category right but calls it low severity, with only about 50% confidence. It has never seen words like 'fried' or 'everywhere'. That is exactly why the answer is advisory and why low confidence should send it to a person."

## 6. Security and speed (45 s)

**Say:** "A NetworkPolicy only lets the web app's pods talk to the model. Any other pod is blocked."

```bash
kubectl get networkpolicy ml-infer-clients
cat evidence/blocked.txt
cat evidence/timing.txt
```

**Point out:** the blocked pod's request times out; requests from the web pod come back well under 500 ms.

## 7. Wrap up (30 s)

**Say:** "Every push runs GitHub Actions, which checks that the data reproduces, the model passes 0.80 accuracy, the image is under 600 MB, and the service answers in under 500 ms. The runbook, architecture and QA report are in the repo. If I kept going, I'd train on real ticket titles and route low-confidence answers to a person automatically."
