#!/usr/bin/env bash
# OCR German text in an image and translate it to English.
# Usage: ocr-translate.sh [--print|--ocr-only] <image> [monitor]
#        ocr-translate.sh --warm
#   default   : English -> clipboard + overlay (German shown below it)
#   --print   : write German and English to stdout only (for testing)
#   --ocr-only: write the cleaned-up German OCR text only (no translation; for benchmarks)
#   --warm    : start the RapidOCR daemon in the background (called when the selector opens)
# OCR engine: RapidOCR via a resident daemon (ocr_daemon.py, venv from setup-venv.sh);
# never falls back to tesseract (much worse on game text); opt in with OCR_ENGINE=tesseract.
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OCR_VENV="${OCR_VENV:-$HOME/.local/state/quickshell/ocr-venv}"
RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
SOCK="$RUNTIME_DIR/ocr-translate.sock"
DAEMON_LOG="$RUNTIME_DIR/ocr-translate-daemon.log"

start_daemon() { # no-op if already running (daemon holds a lock); returns 1 if no venv
    [[ -x "$OCR_VENV/bin/python" ]] || return 1
    setsid -f "$OCR_VENV/bin/python" -I "$SCRIPT_DIR/ocr_daemon.py" >>"$DAEMON_LOG" 2>&1 </dev/null
}

if [[ "${1:-}" == "--warm" ]]; then start_daemon; exit 0; fi

mode=translate
case "${1:-}" in
    --print) mode=print; shift ;;
    --ocr-only) mode=ocr; shift ;;
esac
image="${1:-}"
monitor="${2:-}" # where to show the result; empty = focused monitor

notify() { # $1 summary, $2 body
    notify-send -a "Translate" -i accessories-dictionary -t 20000 "$1" "$2"
}
fail() {
    if [[ $mode != translate ]]; then echo "error: $1" >&2; else notify "Translate failed" "$1"; fi
    exit 1
}

ocr_rapidocr() { # $1 image; fails if the daemon can't be reached within ~6 s
    command -v socat >/dev/null || return 1
    local path out
    path="$(realpath "$1")"
    # Usually the daemon is already warm (started by --warm when the selector opened).
    out="$(printf '%s\n' "$path" | socat -t 15 - UNIX-CONNECT:"$SOCK" 2>/dev/null)" && { printf '%s' "$out"; return 0; }
    # Not running, still loading, or a stale socket after a crash: (re)start it and retry.
    # The daemon replaces a stale socket once its engine is warm.
    start_daemon || return 1
    for _ in $(seq 60); do
        sleep 0.1
        out="$(printf '%s\n' "$path" | socat -t 15 - UNIX-CONNECT:"$SOCK" 2>/dev/null)" && { printf '%s' "$out"; return 0; }
    done
    return 1
}

ocr_tesseract() { # $1 image
    local work rc
    work="$(mktemp -d)"
    # Game text is often small and on busy backgrounds: grayscale + upscale helps tesseract a lot.
    magick "$1" -colorspace Gray -resize 200% "$work/prep.png" \
        && tesseract "$work/prep.png" stdout -l deu --psm 6 2>/dev/null
    rc=$?; rm -rf "$work"; return $rc
}

[[ -f "$image" ]] || fail "No image: $image"
cp -f "$image" "$RUNTIME_DIR/ocr-translate-last.png" 2>/dev/null # last snip, for debugging bad reads

case "${OCR_ENGINE:-auto}" in
    tesseract) german="$(ocr_tesseract "$image")" || fail "OCR failed (is tesseract-data-deu installed?)" ;;
    *)         german="$(ocr_rapidocr "$image")" || fail "RapidOCR unavailable (run scripts/ocr/setup-venv.sh)" ;;
esac

# Drop UI noise (sliders, icons, borders): stand-alone dash/bar runs, and lines with < 3 letters.
german="$(printf '%s\n' "$german" | sed -E 's/(^|[[:space:]])[-—–_|=~.,]+([[:space:]]|$)/\1\2/g; s/[[:space:]]+/ /g; s/^ //; s/ $//' \
    | awk '{ l = $0; n = gsub(/[A-Za-zÄÖÜäöüß]/, "", l); if (n >= 3 || $0 == "") print }')"

# Re-join lines wrapped by the layout: "Fort-\nschritt" -> "Fortschritt", single newlines -> space,
# blank lines stay paragraph breaks.
german="$(printf '%s\n' "$german" | sed 's/[[:space:]]*$//' | awk '
    BEGIN { para = "" }
    /^$/ { if (para != "") { print para; print ""; para = "" } ; next }
    {
        if (para == "") para = $0
        else if (para ~ /[A-Za-zÄÖÜäöüß]-$/) para = substr(para, 1, length(para) - 1) $0
        else para = para " " $0
    }
    END { if (para != "") print para }
' | sed -e :a -e '/^\n*$/{$d;N;ba' -e '}')"

[[ -n "${german//[[:space:]]/}" ]] || fail "No German text recognized in the selection"

if [[ $mode == ocr ]]; then printf '%s\n' "$german"; exit 0; fi

# Same Google endpoint translate-shell uses, called directly: ~0.1-0.2 s vs 0.15-1.1 s for `trans`
# (gawk startup + extra requests). `trans` stays as fallback.
translate_direct() {
    curl -sf --max-time 5 --get 'https://translate.googleapis.com/translate_a/single' \
        --data-urlencode 'client=gtx' --data-urlencode 'sl=de' --data-urlencode 'tl=en' \
        --data-urlencode 'dt=t' --data-urlencode "q=$1" \
        | jq -er '.[0] | map(.[0] // "") | join("")'
}
english="$(translate_direct "$german" 2>/dev/null)" \
    || english="$(trans -brief -no-bidi -no-ansi de:en "$german" 2>/dev/null)"
[[ -n "${english//[[:space:]]/}" ]] || fail "Translation failed (offline?). German text: $german"

if [[ $mode == print ]]; then
    printf 'DE: %s\nEN: %s\n' "$german" "$english"
    exit 0
fi

printf '%s' "$english" | wl-copy
# Full-text overlay (readable over fullscreen games); notification popups truncate long text.
# `qs ipc call` exits 0 even on "Function not found"; success prints nothing, so any output = failure.
if ! ipc_out="$(qs -c ii ipc call ocrTranslate display "$english" "$german" "$monitor" 2>&1)" || [[ -n "$ipc_out" ]]; then
    notify "$english" "🇩🇪 $german"
fi
