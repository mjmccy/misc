#!/bin/zsh

set -euo pipefail

SOURCE_ROOT="/Users/martinmccoy/Library/CloudStorage/GoogleDrive-martinmccoy1007@gmail.com/My Drive/Bear Death Follow-Up"
WORK_DIR="$HOME/Desktop/Bear Death Print Prep"
PDF_DIR="$WORK_DIR/PDFs"
HEIC_LIST="$WORK_DIR/HEIC_files.txt"
DOCX_LIST="$WORK_DIR/DOCX_files.txt"

mkdir -p "$PDF_DIR"
: > "$HEIC_LIST"
: > "$DOCX_LIST"

SOFFICE=""
if [[ -x "/Applications/LibreOffice.app/Contents/MacOS/soffice" ]]; then
  SOFFICE="/Applications/LibreOffice.app/Contents/MacOS/soffice"
elif (( $+commands[soffice] )); then
  SOFFICE="$(command -v soffice)"
fi

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

function unique_pdf_path() {
  local candidate="$1"
  if [[ ! -e "$candidate" ]]; then
    print -r -- "$candidate"
    return
  fi

  local base="${candidate:r}"
  local ext=".pdf"
  local n=2

  while [[ -e "${base}__${n}${ext}" ]]; do
    (( n += 1 ))
  done

  print -r -- "${base}__${n}${ext}"
}

integer heic_count=0
integer docx_count=0
integer pdf_count=0
integer print_count=0
integer fail_count=0

print "Scanning: $SOURCE_ROOT"
print "Output PDFs: $PDF_DIR"
print ""

while IFS= read -r -d '' file; do
  ext="${file:e:l}"
  rel="${file#$SOURCE_ROOT/}"
  safe_rel="${rel//\//__}"
  safe_stem="${safe_rel%.*}"
  out_pdf="$(unique_pdf_path "$PDF_DIR/${safe_stem}.pdf")"

  if [[ "$ext" == "heic" ]]; then
    print -r -- "$file" >> "$HEIC_LIST"
    (( heic_count += 1 ))

    if sips -s format pdf "$file" --out "$out_pdf" >/dev/null 2>&1; then
      (( pdf_count += 1 ))
      if lp "$out_pdf" >/dev/null 2>&1; then
        (( print_count += 1 ))
        print "PRINTED HEIC -> PDF: $rel"
      else
        (( fail_count += 1 ))
        print "FAILED TO PRINT HEIC PDF: $rel"
      fi
    else
      (( fail_count += 1 ))
      print "FAILED TO CONVERT HEIC: $rel"
    fi

  elif [[ "$ext" == "docx" ]]; then
    print -r -- "$file" >> "$DOCX_LIST"
    (( docx_count += 1 ))

    if [[ -z "$SOFFICE" ]]; then
      (( fail_count += 1 ))
      print "SKIPPED DOCX, LibreOffice not found: $rel"
      continue
    fi

    cp "$file" "$tmpdir/"
    local_copy="$tmpdir/${file:t}"

    if "$SOFFICE" --headless --convert-to pdf --outdir "$tmpdir" "$local_copy" >/dev/null 2>&1; then
      converted="$tmpdir/${local_copy:t:r}.pdf"

      if [[ -f "$converted" ]]; then
        mv "$converted" "$out_pdf"
        (( pdf_count += 1 ))

        if lp "$out_pdf" >/dev/null 2>&1; then
          (( print_count += 1 ))
          print "PRINTED DOCX -> PDF: $rel"
        else
          (( fail_count += 1 ))
          print "FAILED TO PRINT DOCX PDF: $rel"
        fi
      else
        (( fail_count += 1 ))
        print "DOCX CONVERT REPORTED SUCCESS BUT NO PDF FOUND: $rel"
      fi
    else
      (( fail_count += 1 ))
      print "FAILED TO CONVERT DOCX: $rel"
    fi
  fi
done < <(find "$SOURCE_ROOT" -type f \( -iname "*.heic" -o -iname "*.docx" \) -print0)

print ""
print "Done."
print "HEIC found: $heic_count"
print "DOCX found: $docx_count"
print "PDFs created: $pdf_count"
print "PDFs sent to printer: $print_count"
print "Failures/skips: $fail_count"
print ""
print "HEIC inventory: $HEIC_LIST"
print "DOCX inventory: $DOCX_LIST"
print "PDF output folder: $PDF_DIR"

if [[ $docx_count -gt 0 && -z "$SOFFICE" ]]; then
  print ""
  print "LibreOffice was not found, so DOCX files were skipped."
  print "Install LibreOffice, then rerun this script."
fi
