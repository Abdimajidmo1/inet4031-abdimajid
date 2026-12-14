import csv
import json
from pathlib import Path

import joblib
from sklearn.dummy import DummyClassifier
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score, f1_score
from sklearn.model_selection import train_test_split
from sklearn.pipeline import make_pipeline

HERE = Path(__file__).parent

rows = list(csv.DictReader(open(HERE / "data" / "incidents.csv")))
titles = [r["title"] for r in rows]
metrics = {"rows": len(rows)}
models = {}

for target in ["category", "severity"]:
    labels = [r[target] for r in rows]
    x_train, x_test, y_train, y_test = train_test_split(
        titles, labels, test_size=0.2, random_state=42, stratify=labels
    )
    baseline = DummyClassifier(strategy="most_frequent").fit(x_train, y_train)
    model = make_pipeline(TfidfVectorizer(ngram_range=(1, 2)), LogisticRegression(max_iter=1000))
    model.fit(x_train, y_train)
    b = baseline.predict(x_test)
    m = model.predict(x_test)
    metrics[target] = {
        "test_rows": len(y_test),
        "model_accuracy": round(accuracy_score(y_test, m), 3),
        "model_macro_f1": round(f1_score(y_test, m, average="macro"), 3),
        "baseline_accuracy": round(accuracy_score(y_test, b), 3),
        "baseline_macro_f1": round(f1_score(y_test, b, average="macro", zero_division=0), 3),
    }
    models[target] = model

joblib.dump(models, HERE / "service" / "model.joblib")
(HERE / "metrics.json").write_text(json.dumps(metrics, indent=2) + "\n")
print(json.dumps(metrics, indent=2))

if metrics["severity"]["model_accuracy"] < 0.80:
    raise SystemExit("severity accuracy is below 0.80")
