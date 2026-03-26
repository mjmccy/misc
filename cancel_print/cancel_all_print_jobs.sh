#!/bin/bash

set -euo pipefail

echo "Current print jobs:"
lpstat -o || true
echo

jobs="$(lpstat -o | awk '{print $1}')"

if [[ -z "${jobs:-}" ]]; then
  echo "No print jobs found."
  exit 0
fi

echo "$jobs" | while IFS= read -r job; do
  [[ -n "$job" ]] || continue
  echo "Cancelling: $job"
  cancel "$job"
done

echo
echo "Remaining print jobs:"
lpstat -o || true
echo "Done."