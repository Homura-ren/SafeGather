# SafeGather - Agent Instructions

## Project Overview
Research literature repository for crowd monitoring, mass gathering safety, and video anomaly detection (focus: Hajj, Kumbh Mela, dense crowd scenarios). Contains arXiv paper PDFs, metadata spreadsheet, and markdown notes.

## Key Directories
- `literature/urls.txt` — arXiv URLs (one per line, `/pdf/` or `/abs/` both work)
- `literature/pdfs/` — downloaded PDFs (gitignored)
- `literature/papers/papers.csv` — paper metadata (ID, title, URL, takeaway, method, data, results, limitations, future work)
- `literature/notes/*.md` — per-paper markdown summaries
- `literature/notes/assets/` — images referenced in notes
- `scripts/fetchPapers.sh` — downloads PDFs from urls.txt

## Commands
```bash
# Fetch new papers from urls.txt
./scripts/fetchPapers.sh

# View papers spreadsheet
cat literature/papers/papers.csv | head
```

## Script Behavior (fetchPapers.sh)
- Converts `/abs/` URLs to `/pdf/` automatically
- Skips if any version exists locally (matches `2606.05185*`)
- Validates PDF magic bytes (`%PDF-`) after download, deletes invalid
- Prompts `[y/N]` to remove orphaned PDFs (local but not in urls.txt)
- Uses `wget --content-disposition` to preserve server filename (includes version)

## Data Notes
- `papers.csv` is the canonical metadata source (also `.xlsx`/`.ods`)
- Paper IDs are arXiv IDs: `YYYY.NNNNN` (e.g., `2606.05185`)
- Notes in `literature/notes/` use ID as filename prefix

## Git
- `literature/pdfs/` is gitignored (`.gitignore: literature/pdfs/*`)
- PDFs removed from tracking with `git rm -r --cached literature/pdfs/`

## Conventions
- One URL per line in `urls.txt`
- Comments/empty lines skipped
- Notes: `ID-ShortName.md` format (e.g., `2612.12805-Instruct2Alert.md`)