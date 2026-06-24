#!/usr/bin/env bash
# Builds the PDF Lambda deployment package: infra/lambda/po_pdf/dist/po_pdf.zip
# Cross-platform (uses Python for both install and zip — no `zip` binary needed).
# Run before `terraform apply` (and again whenever handler.py changes).
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# The Python command differs across shells/OSes (python vs python3 vs py).
# Pick whichever exists so this works in Git Bash, WSL, macOS and Linux.
PY=""
for c in python3 python py; do
  if command -v "$c" >/dev/null 2>&1; then PY="$c"; break; fi
done
if [ -z "$PY" ]; then
  echo "ERROR: no Python found (tried python3, python, py)." >&2
  echo "On Windows, run build.ps1 in PowerShell instead." >&2
  exit 1
fi
echo "Using $("$PY" --version 2>&1) ($PY)"

rm -rf "$HERE/build" "$HERE/dist"
mkdir -p "$HERE/build" "$HERE/dist"

# fpdf2 pulls Pillow (native wheels), so we MUST fetch Linux wheels matching the
# Lambda runtime even when building on Windows/macOS. --no-user overrides a global
# `pip --user` default that conflicts with --target.
"$PY" -m pip install --no-user --upgrade \
  --platform manylinux2014_x86_64 \
  --implementation cp \
  --python-version 3.12 \
  --only-binary=:all: \
  -r "$HERE/requirements.txt" -t "$HERE/build"
cp "$HERE/handler.py" "$HERE/build/"

"$PY" -c "import shutil,sys; shutil.make_archive(sys.argv[1],'zip',sys.argv[2])" \
  "$HERE/dist/po_pdf" "$HERE/build"

echo "Built $HERE/dist/po_pdf.zip"
