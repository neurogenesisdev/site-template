#!/usr/bin/env bash
# Human-run deploy to Cloudflare Pages. Agents must never run this.
#
# Secrets come from ~/.config/secrets/<project>.env, where <project> is the
# name of this repo directory. That file must define at least:
#   CLOUDFLARE_API_TOKEN=...   (Pages: Edit permission)
#   CF_PAGES_PROJECT=...       (Cloudflare Pages project name)
# Optionally CLOUDFLARE_ACCOUNT_ID if the token can see more than one account.
# Nothing is ever written into the repo; *.env is gitignored as a safety net.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"
project="$(basename "$PWD")"
secrets="${HOME}/.config/secrets/${project}.env"

if [[ -f "$secrets" ]]; then
  perms="$(stat -c '%a' "$secrets" 2>/dev/null || stat -f '%Lp' "$secrets")"
  if [[ "$perms" != "600" && "$perms" != "400" ]]; then
    echo "deploy.sh: refusing to use $secrets with permissions $perms (chmod 600 it)." >&2
    exit 1
  fi
  set -a
  # shellcheck disable=SC1090
  . "$secrets"
  set +a
else
  echo "deploy.sh: no secrets file at $secrets (continuing with the current environment)." >&2
fi

if [[ -z "${CLOUDFLARE_API_TOKEN:-}" ]]; then
  echo "deploy.sh: CLOUDFLARE_API_TOKEN is not set. Put it into $secrets or export it. Aborting." >&2
  exit 1
fi
if [[ -z "${CF_PAGES_PROJECT:-}" ]]; then
  echo "deploy.sh: CF_PAGES_PROJECT is not set. Put it into $secrets or export it. Aborting." >&2
  exit 1
fi

# Only deployable content is scanned: src/ (pages, layout, client data) and
# public/ (static assets). Docs, scripts and skills legitimately mention the marker.
placeholders="$(grep -rIl 'TODO-CLIENT' src public || true)"
if [[ -n "$placeholders" ]]; then
  echo "deploy.sh: TODO-CLIENT placeholders are still present in deployable content:" >&2
  printf '  %s\n' $placeholders >&2
  echo "deploy.sh: fill them in before deploying. Aborting." >&2
  exit 1
fi

echo "==> Building"
npm run build

echo "==> Deploying dist/ to Cloudflare Pages project '$CF_PAGES_PROJECT'"
npx wrangler pages deploy dist --project-name "$CF_PAGES_PROJECT"

echo "==> Deployed."
