# SafeGather

Research & prototype system for crowd safety at mass gatherings (Hajj, Kumbh Mela, dense events). Combines literature review, detection models, risk forecasting, and response planning.

## Structure

```
SafeGather/
├── configs/           # Model thresholds, camera feeds, zone configs (YAML)
├── data/              # Datasets (raw/ & processed/ — gitignored)
├── docs/              # Diagrams, milestone reviews, final report
├── literature/        # Paper corpus (PDFs gitignored)
│   ├── urls.txt       # arXiv URLs for automated fetching
│   ├── papers.csv     # Metadata: ID, title, method, results, etc.
│   ├── notes/         # Per-paper markdown summaries
│   └── pdfs/          # Downloaded PDFs (local only)
├── scripts/
│   └── fetch_papers.sh  # Downloads PDFs from urls.txt
├── notebooks/         # Exploratory Jupyter notebooks
├── src/safegather/    # Core Python package
│   ├── detection/     # O1: Counting, tracking, anomaly/fall detection
│   ├── risk/          # O2: Surge forecasting, crush/health scoring
│   ├── response/      # O3–O4: Evacuation sim, dispatch & routing
│   ├── privacy/       # Anonymization / masking
│   └── app/           # Dashboard / alert API prototype
└── tests/             # Unit & pipeline smoke tests
```

## Quick Start

```bash
# Fetch literature PDFs
./scripts/fetch_papers.sh

# View paper index
cat literature/papers.csv | head
```

## Objectives

| ID | Goal |
|----|------|
| O1 | Real-time crowd counting, tracking, anomaly & fall detection |
| O2 | Surge forecasting & crush/health risk scoring |
| O3 | Evacuation simulation & dynamic routing |
| O4 | Guard/medical dispatch optimization |
| O5 | Privacy-preserving monitoring (anonymization) |

## Literature Workflow

1. Add arXiv URLs to `literature/urls.txt` (one per line)
2. Run `./scripts/fetch_papers.sh` — downloads PDFs, validates, prompts to remove orphans
3. Add metadata to `literature/papers.csv`
4. Write notes in `literature/notes/ID-ShortName.md`






















