#!/bin/bash

set -euo pipefail

SOURCE_ROOT="/Users/martinmccoy/Library/CloudStorage/GoogleDrive-martinmccoy1007@gmail.com/My Drive/Bear Death Follow-Up"
DEST_DIR="$HOME/Desktop/Bear Death Follow-Up Flattened"

mkdir -p "$DEST_DIR"

find "$SOURCE_ROOT" -type f ! -name ".DS_Store" ! -path "$DEST_DIR/*" | while IFS= read -r file; do
  base="$(basename "$file")"
  name="${base%.*}"
  ext=""
  dest="$DEST_DIR/$base"

  if [[ "$base" == *.* && "$name" != "$base" ]]; then
    ext=".${base##*.}"
  else
    name="$base"
  fi

  counter=2
  while [[ -e "$dest" ]]; do
    dest="$DEST_DIR/${name}__${counter}${ext}"
    ((counter++))
  done

  cp -p "$file" "$dest"
done

echo "Done."
echo "Flattened files copied to:"
echo "$DEST_DIR"