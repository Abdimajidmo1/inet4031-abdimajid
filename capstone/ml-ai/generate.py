import csv
import random
from pathlib import Path

SEED = 4031
ROWS = 6000

SUBJECTS = {
    "scanners": ["handheld scanner", "barcode scanner", "scan gun", "RF gun"],
    "dispatch_app": ["dispatch app", "route planner", "driver app", "load board"],
    "printers": ["label printer", "Zebra printer", "packing slip printer", "dock printer"],
    "logins": ["login", "password reset", "MFA prompt", "user account"],
    "network": ["wifi", "network", "access point", "internet link"],
}

PROBLEMS = ["not working", "keeps failing", "is down", "is very slow", "shows an error", "will not start"]

SCOPES = {
    "low": ["at Depot {n}", "for one user at Depot {n}", "on dock door {n}"],
    "medium": ["for everyone at Depot {n}", "across Depot {n}", "blocking shipping at Depot {n}"],
    "high": ["at every depot", "company-wide", "full outage across all sites"],
}


def main():
    rng = random.Random(SEED)
    out = Path(__file__).parent / "data" / "incidents.csv"
    out.parent.mkdir(exist_ok=True)
    with out.open("w", newline="") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(["id", "title", "category", "severity"])
        for i in range(1, ROWS + 1):
            category = rng.choice(list(SUBJECTS))
            severity = rng.choices(["low", "medium", "high"], weights=[55, 30, 15])[0]
            where = rng.choice(SCOPES[severity]).format(n=rng.randint(1, 12))
            title = f"{rng.choice(SUBJECTS[category])} {rng.choice(PROBLEMS)} {where}"
            if rng.random() < 0.05:
                severity = rng.choice(["low", "medium", "high"])
            if rng.random() < 0.05:
                category = rng.choice(list(SUBJECTS))
            w.writerow([i, title, category, severity])
    print(f"wrote {ROWS} rows to {out}")


if __name__ == "__main__":
    main()
