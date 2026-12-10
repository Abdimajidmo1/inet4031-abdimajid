# ML and AI Track: Architecture

Made by Abdimajid. Ungraded practice.

## What it does

A small service reads a ticket title and suggests a **category** and a **severity**. The suggestion is advisory only. A person on the Support Desk makes the final decision.

## Diagram

```mermaid
flowchart LR
  subgraph VM["Ubuntu VM (VirtualBox)"]
    subgraph K3S["k3s cluster, default namespace"]
      web["web (Flask app)<br/>app: web"]
      db["db (PostgreSQL)<br/>tickets table"]
      infer["ml-infer (Flask + scikit-learn)<br/>port 5001, 256Mi limit"]
      np["NetworkPolicy ml-infer-clients<br/>allow only app: web on TCP 5001"]
    end
    gen["generate.py → data/incidents.csv"]
    train["train.py → model.joblib + metrics.json"]
  end
  web --> db
  web -->|POST /predict| infer
  np -.protects.- infer
  gen --> train --> infer
```

## Labels: where they live and why

Labels live in `data/incidents.csv`, not in the `tickets` table. That keeps the synthetic training data apart from the app's database, and it doesn't change the schema the web app depends on.

## Labeling policy

- **Categories (5):** scanners, dispatch_app, printers, logins, network. The category comes from the device or system named in the title.
- **Severity (3):**
  - **high** for every depot, company-wide, or a full outage
  - **medium** for a whole depot, or anything blocking shipping
  - **low** for one user, one door, or one depot device
- **Noise:** 5% of severities and 5% of categories are randomly changed. Real labels are messy, and without noise the model would score a perfect 1.0. That score would only measure my own rules.
- **Seed:** the seed is 4031, so the same file comes out on every run.

## Model

There are two scikit-learn pipelines, `TfidfVectorizer` followed by `LogisticRegression`, one for each target. The split is 80/20, stratified, with `random_state=42`. A `DummyClassifier(most_frequent)` is the baseline. Results are in `metrics.json`.

## API contract

```
GET  /health   → {"status": "ok"}
POST /predict  {"title": "Handheld scanner at Depot 4 will not sync"}
             → {"title": "...", "category": "scanners", "severity": "low",
                "confidence": 0.9, "advisory": true}
POST /predict  {}  → 400 {"error": "title is required"}
```

`confidence` is the lower of the two top-class probabilities from `predict_proba`. `advisory: true` tells the agent that this is only a suggestion.

## Network

- `ml-infer-clients` selects `app: ml-infer` and allows ingress only from `app: web` on TCP 5001. Every other pod is blocked.
- `kubectl port-forward` still works for testing.

## Limits

- The model only learned the rules I wrote, so its accuracy says nothing about how it would do on real tickets.
- New wording, like a new system name, will confuse it.
- Low confidence means a person should look more closely.
