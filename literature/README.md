# Literature Corpus

Paper collection for SafeGather objectives (O1–O5).

## Files

- `urls.txt` — arXiv URLs (one per line) for automated fetching
- `papers.csv` — Canonical metadata: ID, title, URL, takeaway, method, data, results, limitations, future work
- `notes/` — Per-paper markdown summaries (`ID-ShortName.md`)
- `notes/assets/` — Screenshots/figures referenced in notes
- `papers/` — Source spreadsheets (.xlsx, .ods, .csv)
- `pdfs/` — Downloaded PDFs (gitignored, local only)

## Workflow

1. Add URLs to `urls.txt`
2. Run `../scripts/fetch_papers.sh` — downloads & validates PDFs
3. Add row to `papers.csv`
4. Write note in `notes/ID-ShortName.md`