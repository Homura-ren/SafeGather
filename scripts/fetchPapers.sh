#!/usr/bin/env bash
# Fetch papers from arXiv URLs in literature/urls.txt to literature/pdfs/
# Skips download if any version of the paper already exists in pdfs/
# Prompts to remove local PDFs not referenced in urls.txt
# Only downloads PDFs (converts /abs/ to /pdf/, skips non-PDF URLs)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
URLS_FILE="$PROJECT_ROOT/literature/urls.txt"
PDFS_DIR="$PROJECT_ROOT/literature/pdfs"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Check if urls.txt exists
if [[ ! -f "$URLS_FILE" ]]; then
    echo -e "${RED}Error: $URLS_FILE not found${NC}" >&2
    exit 1
fi

# Create pdfs directory if it doesn't exist
mkdir -p "$PDFS_DIR"

# Normalize arXiv URL to PDF URL (converts /abs/ to /pdf/, ensures .pdf suffix)
normalize_to_pdf_url() {
    local url="$1"
    # Convert /abs/ to /pdf/
    url="${url/arxiv.org\/abs/arxiv.org\/pdf}"
    # Ensure .pdf suffix
    if [[ ! "$url" =~ \.pdf$ ]]; then
        url="${url}.pdf"
    fi
    echo "$url"
}

# Extract arXiv IDs from urls.txt (handles both /pdf/ and /abs/ URLs, strips versions)
# Returns unique sorted list
get_url_arxiv_ids() {
    grep -E '^https://arxiv\.org/(abs|pdf)/' "$URLS_FILE" \
        | sed -E 's|.*/([0-9]{4}\.[0-9]{5}).*|\1|' \
        | sort -u
}

# Extract arXiv IDs from local PDF files (strips version suffix like v1, v2, and .pdf extension)
get_local_arxiv_ids() {
    find "$PDFS_DIR" -maxdepth 1 -type f \( -name '*.pdf' -o -name '[0-9]*.[0-9]*' \) \
        | sed -E 's|.*/([0-9]{4}\.[0-9]{5})(v[0-9]+)?(\.pdf)?$|\1|' \
        | sort -u
}

# Verify downloaded file is a PDF (check magic bytes)
is_pdf() {
    local file="$1"
    [[ -f "$file" ]] && head -c 5 "$file" | grep -q '^%PDF-'
}

# Counter for statistics
downloaded=0
skipped=0
failed=0

echo "Fetching papers from $URLS_FILE to $PDFS_DIR"
echo "----------------------------------------"

# Read each URL from the file
while IFS= read -r url; do
    # Skip empty lines and comments
    [[ -z "$url" || "$url" =~ ^[[:space:]]*# ]] && continue

    # Normalize to PDF URL (convert /abs/ to /pdf/, add .pdf if missing)
    pdf_url=$(normalize_to_pdf_url "$url")

    # Extract arXiv ID from URL (e.g., 2606.05185 from https://arxiv.org/pdf/2606.05185.pdf)
    arxiv_id=$(basename "$pdf_url" .pdf)

    # Check if any file with this arXiv ID prefix exists in pdfs/
    if find "$PDFS_DIR" -maxdepth 1 -name "${arxiv_id}*" -type f | grep -q .; then
        echo -e "${YELLOW}[SKIP]${NC} $arxiv_id (already exists)"
        skipped=$((skipped + 1))
        continue
    fi

    echo -e "${GREEN}[DOWNLOAD]${NC} $arxiv_id"

    # Download using wget
    # -q: quiet, --show-progress: show progress bar
    # -P: directory prefix
    # --content-disposition: use server-provided filename (includes version)
    if wget -q --show-progress -P "$PDFS_DIR" --content-disposition "$pdf_url"; then
        # Find the downloaded file (wget uses server-provided name)
        downloaded_file=$(find "$PDFS_DIR" -maxdepth 1 -name "${arxiv_id}*" -type f -newer "$URLS_FILE" 2>/dev/null | head -1)
        # Fallback: find any matching file
        [[ -z "$downloaded_file" ]] && downloaded_file=$(find "$PDFS_DIR" -maxdepth 1 -name "${arxiv_id}*" -type f | head -1)
        
        # Verify it's a PDF
        if [[ -n "$downloaded_file" ]] && is_pdf "$downloaded_file"; then
            echo -e "${GREEN}[OK]${NC} $arxiv_id downloaded"
            downloaded=$((downloaded + 1))
        else
            echo -e "${RED}[FAIL]${NC} $arxiv_id (not a valid PDF)"
            [[ -n "$downloaded_file" ]] && rm -f "$downloaded_file"
            failed=$((failed + 1))
        fi
    else
        echo -e "${RED}[FAIL]${NC} $arxiv_id (download failed)"
        failed=$((failed + 1))
    fi
done < "$URLS_FILE"

echo "----------------------------------------"
echo -e "Summary: ${GREEN}$downloaded downloaded${NC}, ${YELLOW}$skipped skipped${NC}, ${RED}$failed failed${NC}"

# Check for local PDFs not in urls.txt
echo ""
echo -e "${BLUE}Checking for local PDFs not in urls.txt...${NC}"

# Get IDs from both sources
url_ids=$(get_url_arxiv_ids)
local_ids=$(get_local_arxiv_ids)

# Find orphaned local PDFs (in local but not in urls)
orphaned_ids=$(comm -23 <(echo "$local_ids") <(echo "$url_ids"))

if [[ -n "$orphaned_ids" ]]; then
    echo -e "${YELLOW}Found local PDFs not referenced in urls.txt:${NC}"
    
    # Show the orphaned files with full names (match any file starting with the arXiv ID)
    while IFS= read -r id; do
        [[ -z "$id" ]] && continue
        find "$PDFS_DIR" -maxdepth 1 -name "${id}*" -type f | while IFS= read -r file; do
            echo "  $(basename "$file")"
        done
    done <<< "$orphaned_ids"
    
    echo ""
    read -r -p "Remove these orphaned PDFs? [y/N] " response
    if [[ "$response" =~ ^[Yy]$ ]]; then
        removed=0
        while IFS= read -r id; do
            [[ -z "$id" ]] && continue
            find "$PDFS_DIR" -maxdepth 1 -name "${id}*" -type f -delete
            removed=$((removed + 1))
        done <<< "$orphaned_ids"
        echo -e "${GREEN}Removed $removed orphaned PDF(s)${NC}"
    else
        echo -e "${YELLOW}Kept orphaned PDFs${NC}"
    fi
else
    echo -e "${GREEN}No orphaned PDFs found${NC}"
fi