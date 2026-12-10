import os

import joblib
from flask import Flask, jsonify, request

app = Flask(__name__)
models = joblib.load(os.path.join(os.path.dirname(__file__), "model.joblib"))


@app.get("/health")
def health():
    return {"status": "ok"}


@app.post("/predict")
def predict():
    title = (request.get_json(silent=True) or {}).get("title", "").strip()
    if not title:
        return jsonify({"error": "title is required"}), 400
    result = {"title": title, "advisory": True}
    confidences = []
    for target, model in models.items():
        probs = model.predict_proba([title])[0]
        best = probs.argmax()
        result[target] = model.classes_[best]
        confidences.append(float(probs[best]))
    result["confidence"] = round(min(confidences), 2)
    return jsonify(result)


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5001)
