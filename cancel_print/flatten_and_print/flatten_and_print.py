#!/usr/bin/env python3

import os
import shutil
import subprocess
from pathlib import Path

# Top-level folder
SOURCE_ROOT = Path("/Users/martinmccoy/Library/CloudStorage/GoogleDrive-martinmccoy1007@gmail.com/My Drive/Bear Death Follow-Up")

# Flat output folder
OUTPUT_DIR = SOURCE_ROOT / "_FLATTENED_FOR_PRINT"

# Set to a printer name string if you want a specific printer.
# Example: PRINTER_NAME = "HP_OfficeJet_Pro_9010"
# Leave as None to use your Mac's default printer.
PRINTER_NAME = None

# File names to ignore
IGNORE_NAMES = {".DS_Store"}

def unique_path(dest_dir: Path, filename: str) -> Path:
    """
    Return a unique path inside dest_dir.
    Example: file.pdf -> file__2.pdf if file.pdf already exists.
    """
    candidate = dest_dir / filename
    if not candidate.exists():
        return candidate

    stem = candidate.stem
    suffix = candidate.suffix
    counter = 2

    while True:
        new_candidate = dest_dir / f"{stem}__{counter}{suffix}"
        if not new_candidate.exists():
            return new_candidate
        counter += 1

def copy_all_files_flat(source_root: Path, output_dir: Path) -> list[Path]:
    output_dir.mkdir(exist_ok=True)

    copied_files = []

    for current_root, dirs, files in os.walk(source_root):
        current_path = Path(current_root)

        # Prevent walking into the output folder itself
        dirs[:] = [d for d in dirs if (current_path / d).resolve() != output_dir.resolve()]

        for file_name in files:
            if file_name in IGNORE_NAMES:
                continue

            source_file = current_path / file_name

            # Extra guard in case output dir content shows up
            if output_dir.resolve() in source_file.resolve().parents:
                continue

            dest_file = unique_path(output_dir, file_name)
            shutil.copy2(source_file, dest_file)
            copied_files.append(dest_file)

    return copied_files

def print_files(files: list[Path], printer_name: str | None = None) -> None:
    for file_path in files:
        cmd = ["lp"]
        if printer_name:
            cmd += ["-d", printer_name]
        cmd.append(str(file_path))

        try:
            result = subprocess.run(cmd, capture_output=True, text=True, check=True)
            print(f"PRINTED: {file_path.name}")
            if result.stdout.strip():
                print(f"  {result.stdout.strip()}")
        except subprocess.CalledProcessError as e:
            print(f"FAILED TO PRINT: {file_path.name}")
            if e.stderr.strip():
                print(f"  {e.stderr.strip()}")
            elif e.stdout.strip():
                print(f"  {e.stdout.strip()}")

def main():
    if not SOURCE_ROOT.exists():
        print(f"Source folder not found: {SOURCE_ROOT}")
        return

    print(f"Copying files from: {SOURCE_ROOT}")
    print(f"Flat output folder:  {OUTPUT_DIR}")
    copied_files = copy_all_files_flat(SOURCE_ROOT, OUTPUT_DIR)

    print(f"\nCopied {len(copied_files)} files.")
    if not copied_files:
        print("No files found.")
        return

    print("\nSending files to printer...")
    print_files(copied_files, PRINTER_NAME)

    print("\nDone.")

if __name__ == "__main__":
    main()