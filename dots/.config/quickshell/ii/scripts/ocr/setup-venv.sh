#!/usr/bin/env bash
# Create the RapidOCR venv used by ocr-translate.sh (Super+Shift+U) and pre-download its models.
# Separate from the shared ii venv: onnxruntime needs its own Python pin and is ~300 MB.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OCR_VENV="${OCR_VENV:-$HOME/.local/state/quickshell/ocr-venv}"

command -v uv >/dev/null || { echo "uv is required (pacman -S uv)" >&2; exit 1; }
uv venv --allow-existing -q -p 3.12 "$OCR_VENV"
VIRTUAL_ENV="$OCR_VENV" uv pip install -q "rapidocr==3.10.0" "onnxruntime==1.32.0"
"$OCR_VENV/bin/python" -I "$SCRIPT_DIR/ocr_daemon.py" --selftest
echo "RapidOCR venv ready: $OCR_VENV"
