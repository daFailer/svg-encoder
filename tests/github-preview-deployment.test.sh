#!/usr/bin/env bash
set -Eeuo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
script="$root/scripts/ci/github-preview-deployment.sh"

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

for slot in 1 2 3 4; do
  bash "$script" check-url svg-encoder "https://svg-encoder-f${slot}.lab.michaelvogtherr.de" \
    || fail "slot $slot should match"
done

for url in \
  'https://svg-encoder-pr-12.lab.michaelvogtherr.de' \
  'https://svg-encoder-f5.lab.michaelvogtherr.de' \
  'https://svg-encoder.lab.michaelvogtherr.de' \
  'https://svg-encoder-f1.lab.michaelvogtherr.de.example' \
  'https://other-app-f1.lab.michaelvogtherr.de'; do
  if bash "$script" check-url svg-encoder "$url"; then
    fail "unexpected feature URL: $url"
  fi
done

if bash "$script" check-url other-app 'https://other-app-f1.lab.michaelvogtherr.de'; then
  fail "a sibling app must not be accepted, even with its own feature URL"
fi

echo "ok"
