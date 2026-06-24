# Builds the PDF Lambda package on Windows/PowerShell: dist/po_pdf.zip
# Equivalent to build.sh. Run from anywhere: powershell -File infra/lambda/po_pdf/build.ps1
$ErrorActionPreference = "Stop"

$here  = Split-Path -Parent $MyInvocation.MyCommand.Path
$build = Join-Path $here "build"
$dist  = Join-Path $here "dist"

if (Test-Path $build) { Remove-Item -Recurse -Force $build }
if (Test-Path $dist)  { Remove-Item -Recurse -Force $dist }
New-Item -ItemType Directory -Force -Path $build, $dist | Out-Null

# Linux wheels for the Lambda runtime, even when building on Windows.
# --no-user overrides a global `pip --user` default that conflicts with --target.
python -m pip install --no-user --upgrade `
  --platform manylinux2014_x86_64 `
  --implementation cp `
  --python-version 3.12 `
  --only-binary=:all: `
  -r (Join-Path $here "requirements.txt") -t $build

Copy-Item (Join-Path $here "handler.py") $build

# Use Python's zipper (correct forward-slash paths for the Linux Lambda runtime).
python -c "import shutil,sys; shutil.make_archive(sys.argv[1],'zip',sys.argv[2])" (Join-Path $dist "po_pdf") $build

Write-Host "Built $(Join-Path $dist 'po_pdf.zip')"
