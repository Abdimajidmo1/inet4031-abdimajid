# QA Report: ML and AI Track

Made by Abdimajid. Ungraded practice. Author and tester: Abdimajid.

| # | Test | Command | Expected | Result |
|---|------|---------|----------|--------|
| 1 | Dataset is reproducible | run `generate.py` twice, then `sha256sum` | both hashes match | |
| 2 | Dataset size and labels | `wc -l data/incidents.csv` | 6001 lines, 5 categories, 3 severities | |
| 3 | Severity accuracy | `cat metrics.json` | `model_accuracy` ≥ 0.80 and above the baseline | |
| 4 | Macro F1 reported | `cat metrics.json` | `model_macro_f1` present for both targets | |
| 5 | Valid request | POST a title to `/predict` | category, severity, confidence, `advisory: true` | |
| 6 | Empty title | POST `{}` to `/predict` | HTTP 400 | |
| 7 | Response time | `evidence/timing.txt` | every run under 500 ms | |
| 8 | Memory limits | `evidence/limits.txt` | 128Mi request and 256Mi limit; my pods total under 512Mi | |
| 9 | Blocked pod | `evidence/blocked.txt` | wget times out | |
| 10 | Allowed pod | the timing run from the web pod | request succeeds | |
| 11 | Image size | `evidence/image-size.txt` | under 600 MB | |
| 12 | Wrong prediction | a title with new wording, for example "Tag printer fried everywhere" | write down what it predicted and why | |

## Individual Reflection

_Write a few sentences after the sprint: what worked, what was hard, and what you would change._
