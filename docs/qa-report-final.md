# QA Report: ML Ticket Helper

Made by Abdimajid. Author and tester: Abdimajid.

| # | Test | Command | Expected | Result |
|---|------|---------|----------|--------|
| 1 | Dataset is reproducible | run `generate.py` twice, then `sha256sum` | both hashes match | Pass: both runs gave `f783c14a…faaa5517` |
| 2 | Dataset size and labels | `wc -l data/incidents.csv` | 6001 lines, 5 categories, 3 severities | Pass: 6001 lines; dispatch_app, logins, network, printers, scanners; low/medium/high |
| 3 | Severity accuracy | `cat metrics.json` | `model_accuracy` ≥ 0.80 and above the baseline | Pass: 0.966 vs 0.533 baseline |
| 4 | Macro F1 reported | `cat metrics.json` | `model_macro_f1` present for both targets | Pass: category 0.965, severity 0.962 |
| 5 | Valid request | POST a title to `/predict` | category, severity, confidence, `advisory: true` | Pass: "Label printer jammed at every depot" → printers, high, 0.96, advisory true |
| 6 | Empty title | POST `{}` to `/predict` | HTTP 400 | Pass: HTTP 400 |
| 7 | Response time | `evidence/timing.txt` | every run under 500 ms | |
| 8 | Memory limits | `evidence/limits.txt` | 128Mi request and 256Mi limit; my pods total under 512Mi | |
| 9 | Blocked pod | `evidence/blocked.txt` | wget times out | |
| 10 | Allowed pod | the timing run from the web pod | request succeeds | |
| 11 | Image size | `evidence/image-size.txt` | under 600 MB | |
| 12 | Wrong prediction | a title with new wording, for example "Tag printer fried everywhere" | write down what it predicted and why | Category right (printers) but severity wrong: low at 0.51 confidence. The model only knows words from the generated data, so "fried" and "everywhere" mean nothing to it, while "every depot" or "full outage" would have pushed it to high. This is why the answer is marked advisory. |

## Individual Reflection

The pipeline worked well: the dataset rebuilds the same every time from the seed, and the model beats the baseline by a wide margin on both severity and category. The hardest part was the Kubernetes side, getting the image imported into k3s and keeping my pods inside the 512Mi memory budget. The model also only understands wording that looks like its generated training data, as test 12 shows. If I did it again, I would train on real or more varied ticket titles and send low-confidence answers to a person to review.
