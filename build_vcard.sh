#!/usr/bin/env bash
# Build a vCard containing a single contact "SPAM BLOCKED" with every number
# from the input file as a TEL entry. Import the resulting .vcf on the phone
# and route the contact to voicemail, or feed it to a call-blocker app.
set -euo pipefail

IN="${1:-spam_numbers.txt}"
OUT="${2:-spam_blocked.vcf}"

if [[ ! -f "$IN" ]]; then
  echo "Input file not found: $IN" >&2
  echo "Usage: $0 [numbers.txt] [out.vcf]" >&2
  exit 1
fi

{
  echo "BEGIN:VCARD"
  echo "VERSION:3.0"
  echo "FN:SPAM BLOCKED"
  echo "N:BLOCKED;SPAM;;;"
  while IFS= read -r num; do
    num="${num//[$'\r\n\t ']/}"
    [[ -n "$num" ]] && echo "TEL;TYPE=CELL:$num"
  done < "$IN"
  echo "END:VCARD"
} > "$OUT"

echo "Wrote $OUT with $(grep -c '^TEL' "$OUT") numbers"
