# Abdimajid: Infrastructure Projects

Made by Abdimajid.

Weekly labs live in `week-3/` to `week-10/`. The ML ticket helper lives in `capstone/ml-ai/`.

## How to run this: ML ticket helper (Ubuntu VM)

This is a small service that suggests a category and a severity for a ticket title.

```bash
git clone https://github.com/Abdimajidmo1/inet4031-abdimajid.git
cd inet4031-abdimajid

sudo apt-get install -y python3 python3-venv curl jq
python3 -m venv ~/ml-ai-venv
~/ml-ai-venv/bin/pip install --no-cache-dir -r capstone/ml-ai/requirements.txt

cd capstone/ml-ai
~/ml-ai-venv/bin/python generate.py
~/ml-ai-venv/bin/python train.py
cd ../..

./capstone/ml-ai/scripts/build-image.sh v1
./week-7/deploy.sh
./capstone/ml-ai/scripts/evidence.sh
```

The full steps are in [`capstone/ml-ai/RUNBOOK.md`](capstone/ml-ai/RUNBOOK.md), the design is in [`capstone/ml-ai/ARCHITECTURE.md`](capstone/ml-ai/ARCHITECTURE.md), and the demo recording plan is in [`capstone/ml-ai/DEMO.md`](capstone/ml-ai/DEMO.md).

GitHub Actions (`.github/workflows/ml-ai.yml`) checks these things on every push:

- the dataset reproduces from the seed
- the model trains to at least 0.80 severity accuracy
- the image builds under 600 MB
- the service answers in under 500 ms
