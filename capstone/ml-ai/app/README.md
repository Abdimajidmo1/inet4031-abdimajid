# ML Ticket Helper: User Guide

Made by Abdimajid.

## What it is

A tool that reads an IT ticket title and suggests:

- **Category:** printers, scanners, network, logins, or dispatch_app
- **Severity:** low, medium, or high
- **Confidence:** how sure the model is, from 0% to 100%

The answer is only a suggestion. A person makes the final call.

## How to use it

1. Open `index.html` in a web browser.
2. Type a ticket title in the box, for example `Label printer jammed at every depot`.
3. Click **Suggest**, or click one of the example buttons.
4. Read the category, severity and confidence.

If confidence is below 70%, the page shows a warning. Have a person check that ticket.

## How it decides severity

- **High:** every depot, company-wide, or a full outage
- **Medium:** a whole depot, or anything blocking shipping
- **Low:** one user, one door, or one device

## How accurate it is

| | Model | Guessing the most common answer |
|---|---|---|
| Category | 96.5% | 20.8% |
| Severity | 96.6% | 53.3% |

It was trained on 6,000 made-up ticket titles and tested on 1,200 it had never seen.

## Limits

- It only knows wording like its training data. New words confuse it. For example, `Tag printer fried everywhere` comes back as low severity, with about 51% confidence.
- It has not been tested on real tickets.

## Where it runs

- **This page:** runs the trained model right in the browser. No server needed.
- **The real service:** a Flask API on Kubernetes (k3s) at `POST /predict`. See `../RUNBOOK.md` to deploy it and `../ARCHITECTURE.md` for the design.
