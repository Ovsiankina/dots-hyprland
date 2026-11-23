# OCR-Translate snip (Super+Shift+U) — short design

**Intent:** snip a screen region, OCR German text, show the English translation. Main use: German text in fullscreen Steam games, without leaving the game (no workspace switch, no windowed mode).

**Goals:** one keybind, region select, German→English only, result visible over a fullscreen game, reuse the existing Quickshell snip mechanism.
**Non-goals:** other language pairs, a translation history UI, offline translation.
**Anti-goals:** anything that steals the game's fullscreen state or moves focus to another workspace.

## Approaches
1. **New action in the existing Quickshell region selector (picked).** Selector is a layer-shell surface on the Overlay layer and freezes the screen via `grim`, so it already draws over fullscreen windows. Adding a `Translate` action reuses selection, cropping and HiDPI scaling. Result shown in a small Overlay-layer panel (see 3).
2. Standalone `grim + slurp` script. Duplicates the selector, diverges from the user's current mechanism — rejected (user asked for the same mechanism).
3. **Result in a dedicated Quickshell overlay panel (picked, added after testing).** Notification popups render over fullscreen but truncate collapsed text to one line, and expanding needs a click (awkward when a game grabs the mouse).

## Design
- `ScreenshotAction.Action.Translate` → crop (magick, same as OCR) → `scripts/ocr/ocr-translate.sh <image>`.
- Script: magick grayscale + 200% upscale → `tesseract -l deu --psm 6` → drop UI noise (stand-alone dash/bar runs, lines with < 3 letters, e.g. slider graphics) → join wrapped lines (keep blank-line paragraphs, fix hyphenated breaks) → `trans -brief -no-bidi de:en` → English to clipboard (`wl-copy`) → `qs -c ii ipc call ocrTranslate display <en> <de> <monitor>`; falls back to `notify-send` if the IPC call fails (note: `qs ipc call` exits 0 on "Function not found", so any output counts as failure; and `show` can't be an IPC function name because it clashes with the `qs ipc show` subcommand). Errors (no text / translate failure) → notification.
- `TranslationResult.qml` (regionSelector module, registered in `IllogicalImpulseFamily.qml`): Overlay layer, top-center on the monitor the snip was taken on (passed through from `RegionSelection` as `screen.name`; keyboard focus may be on another monitor while a game runs), `keyboardFocus: None` so the game keeps input; wraps English (large) + German (small); auto-hides after 8–30 s depending on length, hover pauses, click dismisses.
- `RegionSelection.SnipAction.Translate`, cursor guide label "Translate German → English" (icon `translate`).
- `RegionSelector`: `translate()` function, IPC `region translate`, `GlobalShortcut regionTranslate`.
- Hyprland: `SUPER + SHIFT + U` → `quickshell:regionTranslate`.

## Builder's calls
- Translation engine: `trans` (translate-shell, Google backend) — already installed and used by the sidebar Translator.
- Overlay hide time 8–30 s scaled by text length.
- Bind mirrored into `hyprland/keybinds.conf` so the cheatsheet shows it.

## Verification (2026-11-21)
Real keybind (ydotool) + real drag over Arctic Eggs (Steam/Proton, XWayland, fullscreen=2) on DP-3: game stayed fullscreen on its workspace, no monitor changed workspace, panel shown on DP-3, German menu labels translated (Maus Empfindlichkeit → Mouse Sensitivity …). User confirmed it works in-game.

## Update 2026-11-21: RapidOCR + speed work
**Why:** A/B on 39 real snips from Arctic Eggs (13 frames × tight/generous/very generous, DP-2 2560×1440):
tesseract 8/39 exact (CER 32.8 %, drops lines, hallucinates from dithering), RapidOCR 38/39 (CER 0.1 %).

**Design now:**
- OCR: RapidOCR (PP-OCRv5 latin rec, mobile; onnxruntime, 4 intra-op threads — measured faster than all cores
  and leaves cores to the game) in a resident daemon `scripts/ocr/ocr_daemon.py` on `$XDG_RUNTIME_DIR/ocr-translate.sock`.
  Venv `~/.local/state/quickshell/ocr-venv` (own venv: onnxruntime needs a Python pin, ~300 MB) created by
  `scripts/ocr/setup-venv.sh` (uv, pinned rapidocr 3.10.0 / onnxruntime 1.32.0, pre-downloads models, selftest).
- Warm-up: `RegionSelector.translate()` runs `ocr-translate.sh --warm` when the selector opens, so the ~0.9 s model
  load happens while the user drags. Daemon is single-instance (flock), binds its socket only once warm,
  exits after 15 min idle (OCR_DAEMON_IDLE_SECONDS), cleans its socket on SIGTERM/INT/HUP.
- Client: `socat`; on connect failure (not running / stale socket after kill -9) it (re)starts the daemon and retries ≤ 6 s.
- Line grouping: boxes are padded to ~2–3× glyph height, so lines are split when box centres differ by ≥ 0.3 × height.
  Boxes with score < 0.5 dropped.
- Translation: direct call to the Google endpoint translate-shell uses (`translate.googleapis.com/translate_a/single`,
  curl + jq): 0.1–0.2 s vs 0.15–1.1 s for `trans`. `trans` is the fallback.
- Fallbacks: no venv / daemon unreachable → tesseract path (old preprocessing). `OCR_ENGINE=tesseract|rapidocr` forces one.
- Debug: last snip kept at `$XDG_RUNTIME_DIR/ocr-translate-last.png`; daemon log `$XDG_RUNTIME_DIR/ocr-translate-daemon.log`.

**Measured:** OCR median 0.18 s per snip through the real script (tesseract 0.22 s); live in-game mouse-release →
clipboard 349–394 ms, including the first snip with a cold daemon. Daemon RSS ~170 MB idle, ~650 MB peak.
