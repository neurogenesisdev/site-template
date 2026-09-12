#!/usr/bin/env bash
# Verification gate: build, astro check, Lighthouse on the built site.
# Exit codes: 0 all good, 1 build/check/score failure, 2 no Chrome for Lighthouse.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

MIN_SCORE="${MIN_SCORE:-90}"
PAGES=("/" "/impressum/" "/datenschutz/")
REPORT_DIR="${TMPDIR:-/tmp}/lighthouse-$$"

echo "==> npm run build"
npm run build

echo "==> astro check"
npx astro check

# --- Locate Chrome/Chromium for Lighthouse -----------------------------------
chrome="${CHROME_PATH:-}"
if [[ -z "$chrome" ]]; then
  for candidate in google-chrome google-chrome-stable chromium chromium-browser chrome \
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
    "/Applications/Chromium.app/Contents/MacOS/Chromium"; do
    if [[ -x "$candidate" ]]; then chrome="$candidate"; break; fi
    if command -v "$candidate" >/dev/null 2>&1; then chrome="$(command -v "$candidate")"; break; fi
  done
fi
if [[ -z "$chrome" ]]; then
  cat >&2 <<'MSG'
check.sh: Lighthouse needs Chrome or Chromium and none was found.
Install one of:
  Debian/Ubuntu:  sudo apt install chromium
  Fedora:         sudo dnf install chromium
  macOS:          brew install --cask google-chrome
Or point CHROME_PATH at an existing binary:
  CHROME_PATH=/path/to/chrome npm run check
MSG
  exit 2
fi
export CHROME_PATH="$chrome"
echo "==> Using Chrome at $CHROME_PATH"

# --- Serve the built site ----------------------------------------------------
# Pick a free port (or honour $PORT) and make sure nothing else is answering on
# it before we start, so Lighthouse cannot audit a stray dev server by accident.
if [[ -z "${PORT:-}" ]]; then
  PORT="$(node -e 'const s=require("net").createServer();s.listen(0,"127.0.0.1",()=>{console.log(s.address().port);s.close()})')"
fi
if curl -fsS -o /dev/null "http://127.0.0.1:$PORT/" 2>/dev/null; then
  echo "check.sh: something is already listening on 127.0.0.1:$PORT; refusing to audit an unknown server." >&2
  exit 1
fi

echo "==> Starting preview server on 127.0.0.1:$PORT"
preview_log="$REPORT_DIR.preview.log"
# Astro 7 auto-detects AI-agent environments (CLAUDECODE etc.) and then detaches
# `astro preview` into a background daemon, which breaks our pid/port checks and
# the cleanup below. ASTRO_PREVIEW_BACKGROUND=1 turns that auto-detection off and
# --ignore-lock keeps this throwaway server out of Astro's preview lock file, so
# it neither refuses to start next to a developer's own preview nor leaves a
# stale lock behind when we kill it.
ASTRO_PREVIEW_BACKGROUND=1 node node_modules/astro/bin/astro.mjs preview --ignore-lock \
  --host 127.0.0.1 --port "$PORT" >"$preview_log" 2>&1 &
preview_pid=$!
cleanup() {
  kill "$preview_pid" 2>/dev/null || true
  wait "$preview_pid" 2>/dev/null || true
}
trap cleanup EXIT

ready=0
for _ in $(seq 1 30); do
  if ! kill -0 "$preview_pid" 2>/dev/null; then
    echo "check.sh: preview server exited early:" >&2
    cat "$preview_log" >&2
    exit 1
  fi
  if curl -fsS -o /dev/null "http://127.0.0.1:$PORT/" 2>/dev/null; then ready=1; break; fi
  sleep 1
done
if [[ "$ready" -ne 1 ]]; then
  echo "check.sh: preview server did not become ready on port $PORT." >&2
  cat "$preview_log" >&2
  exit 1
fi

# Verify the server answering is the one we started: the astro preview log
# must announce this port, and the served home page must be our fresh build.
if ! grep -q ":$PORT" "$preview_log"; then
  echo "check.sh: preview process did not report listening on port $PORT:" >&2
  cat "$preview_log" >&2
  exit 1
fi
if ! curl -fsS "http://127.0.0.1:$PORT/" 2>/dev/null | cmp -s - dist/index.html; then
  echo "check.sh: server on port $PORT is not serving dist/index.html; refusing to audit it." >&2
  exit 1
fi
if command -v lsof >/dev/null 2>&1; then
  listener="$(lsof -nP -iTCP:"$PORT" -sTCP:LISTEN -t 2>/dev/null | head -1 || true)"
  if [[ -n "$listener" && "$listener" != "$preview_pid" ]]; then
    echo "check.sh: port $PORT is owned by pid $listener, not our preview ($preview_pid)." >&2
    exit 1
  fi
fi

# --- Lighthouse --------------------------------------------------------------
mkdir -p "$REPORT_DIR"
failed=0
for page in "${PAGES[@]}"; do
  slug="$(echo "$page" | tr -c 'a-zA-Z0-9' '_')"
  report="$REPORT_DIR/$slug.json"
  echo "==> Lighthouse $page"
  npx lighthouse "http://127.0.0.1:$PORT$page" \
    --only-categories=performance,accessibility,best-practices,seo \
    --output=json --output-path="$report" \
    --chrome-flags="--headless=new --no-sandbox --disable-gpu" \
    --quiet
  if ! node -e '
    const [file, page, min] = process.argv.slice(1);
    const r = JSON.parse(require("fs").readFileSync(file, "utf8"));
    let ok = true;
    for (const [id, cat] of Object.entries(r.categories)) {
      const score = Math.round((cat.score ?? 0) * 100);
      const bad = score < Number(min);
      if (bad) ok = false;
      console.log(`    ${bad ? "FAIL" : " ok "}  ${id.padEnd(16)} ${score}`);
    }
    process.exit(ok ? 0 : 1);
  ' "$report" "$page" "$MIN_SCORE"; then
    failed=1
  fi
done

if [[ "$failed" -ne 0 ]]; then
  echo "check.sh: at least one Lighthouse category scored below $MIN_SCORE. Reports: $REPORT_DIR" >&2
  exit 1
fi
echo "==> All checks passed (Lighthouse >= $MIN_SCORE on ${#PAGES[@]} pages). Reports: $REPORT_DIR"
