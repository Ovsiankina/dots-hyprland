#!/usr/bin/env python3
"""Resident RapidOCR server for the OCR-translate snip (Super+Shift+U).

Loading RapidOCR costs ~0.6 s per process; a warm engine reads a snip in ~0.2 s.
This keeps one warm engine around and answers on a Unix socket:
    request : "<image path>\\n"      response: recognized text, one line per text line
It exits by itself after OCR_DAEMON_IDLE_SECONDS without requests (frees ~0.5 GB).

Usage:
    ocr_daemon.py              serve (no-op if another instance already runs)
    ocr_daemon.py --selftest   load models (downloads them on first run), OCR a test image, print it
"""
import fcntl
import os
import signal
import socket
import sys
import threading
import time

RUNTIME_DIR = os.environ.get("XDG_RUNTIME_DIR") or f"/run/user/{os.getuid()}"
SOCK = os.path.join(RUNTIME_DIR, "ocr-translate.sock")
LOCK = SOCK + ".lock"
IDLE_SECONDS = int(os.environ.get("OCR_DAEMON_IDLE_SECONDS", "900"))
# 4 threads measured faster than "all cores" (167 ms vs 272 ms) and leaves cores to the game.
THREADS = int(os.environ.get("OCR_DAEMON_THREADS", "4"))
MIN_SCORE = 0.5  # drop low-confidence boxes (dithering / UI noise)


def log(msg):
    print(f"[ocr-daemon {time.strftime('%H:%M:%S')}] {msg}", file=sys.stderr, flush=True)


def make_engine():
    from rapidocr import RapidOCR
    from rapidocr.utils.typings import LangRec, ModelType, OCRVersion

    return RapidOCR(params={
        "Rec.lang_type": LangRec.LATIN,          # PP-OCRv5 latin model: covers German incl. umlauts/ß
        "Rec.ocr_version": OCRVersion.PPOCRV5,
        "Rec.model_type": ModelType.MOBILE,
        "EngineConfig.onnxruntime.intra_op_num_threads": THREADS,
        "Global.log_level": "error",
    })


def to_lines(result):
    """Group detected boxes into visual lines (top-to-bottom, left-to-right)."""
    if not result.txts:
        return []
    items = []
    for box, txt, score in zip(result.boxes, result.txts, result.scores):
        if score < MIN_SCORE or not txt.strip():
            continue
        ys = [p[1] for p in box]
        items.append(((min(ys) + max(ys)) / 2, max(ys) - min(ys), min(p[0] for p in box), txt.strip()))
    items.sort()
    lines = []  # [center_y, height, [(x, txt), ...]]
    for yc, h, x, txt in items:
        # Detection boxes are padded to ~2-3x the glyph height, so neighbouring lines overlap a lot;
        # boxes on the same line have nearly identical centres -> compare centres against a small fraction.
        if lines and abs(yc - lines[-1][0]) < 0.3 * min(h, lines[-1][1]):
            lines[-1][2].append((x, txt))
        else:
            lines.append([yc, h, [(x, txt)]])
    return [" ".join(t for _, t in sorted(words)) for _, _, words in lines]


UPSCALE_BELOW = 1200  # px, longest side; game UI text at native size is too small for PP-OCR
                      # (an 84x57 snip of "Erhöht" reads as "EONt" 0.64; at 2x it's "Erhöht" 0.9999)


def load_image(path):
    import cv2

    img = cv2.imread(path, cv2.IMREAD_COLOR)
    if img is None:
        raise ValueError(f"cannot read image: {path}")
    if max(img.shape[:2]) < UPSCALE_BELOW:
        img = cv2.resize(img, None, fx=2, fy=2, interpolation=cv2.INTER_CUBIC)
    return img


def warmup_image():
    import cv2
    import numpy as np

    img = np.full((96, 640, 3), 30, np.uint8)
    cv2.putText(img, "Warmup Geschwindigkeit", (12, 62), cv2.FONT_HERSHEY_SIMPLEX, 1.4, (235, 235, 235), 3)
    return img


def selftest():
    t = time.perf_counter()
    engine = make_engine()
    lines = to_lines(engine(warmup_image()))
    print(f"selftest ok in {time.perf_counter() - t:.2f}s: {lines}")
    return 0 if lines else 1


def _exit_on_signal(signum, _frame):
    raise SystemExit(0)  # run the `finally` below so the socket file is removed


def serve():
    for sig in (signal.SIGTERM, signal.SIGINT, signal.SIGHUP):
        signal.signal(sig, _exit_on_signal)
    lock_fd = os.open(LOCK, os.O_CREAT | os.O_RDWR, 0o600)
    try:
        fcntl.flock(lock_fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError:
        return 0  # already running (or starting)

    t = time.perf_counter()
    engine = make_engine()
    engine(warmup_image())  # first inference is slow; pay it now, not on the first snip
    log(f"engine ready in {time.perf_counter() - t:.2f}s (threads={THREADS})")

    if os.path.exists(SOCK):
        os.unlink(SOCK)  # stale socket from a crashed instance (we hold the lock)
    srv = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
    srv.bind(SOCK)  # socket appears only once the engine is warm
    os.chmod(SOCK, 0o600)
    srv.listen(4)
    srv.settimeout(30)

    last_used = time.monotonic()
    try:
        while time.monotonic() - last_used < IDLE_SECONDS:
            try:
                conn, _ = srv.accept()
            except socket.timeout:
                continue
            with conn:
                conn.settimeout(10)
                data = b""
                while not data.endswith(b"\n"):
                    chunk = conn.recv(4096)
                    if not chunk:
                        break
                    data += chunk
                path = data.decode().strip()
                if not path:
                    continue
                last_used = time.monotonic()
                t = time.perf_counter()
                try:
                    lines = to_lines(engine(load_image(path)))
                except Exception as e:  # keep serving
                    log(f"OCR failed for {path}: {e!r}")
                    lines = []
                log(f"{(time.perf_counter() - t) * 1000:.0f} ms, {len(lines)} lines")
                try:
                    conn.sendall(("\n".join(lines) + "\n").encode())
                except OSError:
                    pass
        log("idle timeout, exiting")
    finally:
        srv.close()
        try:
            os.unlink(SOCK)
        except FileNotFoundError:
            pass
    return 0


if __name__ == "__main__":
    sys.exit(selftest() if "--selftest" in sys.argv else serve())
