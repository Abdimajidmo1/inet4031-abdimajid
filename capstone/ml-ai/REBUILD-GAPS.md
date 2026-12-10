# Rebuild Gap Log

Made by Abdimajid.

Fill this in while rebuilding on a fresh VirtualBox VM.

| # | Step | What failed or was missing | Fix (PR) | README updated? |
|---|------|----------------------------|----------|-----------------|
| 1 | | | | |
| 2 | | | | |

Proof of life checklist:

- [ ] `sha256sum data/incidents.csv` matches `evidence/reproducible.txt`
- [ ] `model.joblib` loads (`train.py` runs)
- [ ] One `/predict` request returns a category, a severity and a confidence
