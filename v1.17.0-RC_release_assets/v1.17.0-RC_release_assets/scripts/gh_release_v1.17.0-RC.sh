#!/usr/bin/env bash
# Helper to create a GitHub Release draft for v1.17.0-RC.
# Requires either:
#   (A) GitHub CLI: https://cli.github.com/  (recommended), or
#   (B) curl + GITHUB_TOKEN env var.
# Usage (gh CLI):
#   ./scripts/gh_release_v1.17.0-RC.sh owner/repo path/to/v1.17.0-RC_operator_pack.zip
# Usage (curl fallback):
#   GITHUB_TOKEN=xxxxx ./scripts/gh_release_v1.17.0-RC.sh owner/repo path/to/v1.17.0-RC_operator_pack.zip --curl

set -euo pipefail

TAG="v1.17.0-RC"
REPO="${1:-}"
ASSET="${2:-}"
MODE="${3:-gh}"

if [[ -z "$REPO" || -z "$ASSET" ]]; then
  echo "Usage: $0 owner/repo /path/to/v1.17.0-RC_operator_pack.zip [gh|--curl]"
  exit 2
fi

if [[ ! -f "$ASSET" ]]; then
  echo "Asset not found: $ASSET"
  exit 3
fi

# Locate the release notes file relative to this script
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
NOTES_FILE="${SCRIPT_DIR}/../RELEASE_DRAFT_v1.17.0-RC.md"
if [[ ! -f "$NOTES_FILE" ]]; then
  echo "Release notes not found at: $NOTES_FILE"
  exit 4
fi

if [[ "$MODE" == "--curl" ]]; then
  if [[ -z "${GITHUB_TOKEN:-}" ]]; then
    echo "GITHUB_TOKEN not set"
    exit 5
  fi
  # Create the release (draft)
  API="https://api.github.com/repos/${REPO}/releases"
  BODY=$(jq -Rs --arg tag "$TAG" '{tag_name:$tag, name:$tag, draft:true, prerelease:true, body:.}'
        < "$NOTES_FILE")
  RESPONSE=$(curl -sS -X POST -H "Authorization: token ${GITHUB_TOKEN}"     -H "Accept: application/vnd.github+json"     "$API" -d "$BODY")
  UPLOAD_URL=$(echo "$RESPONSE" | jq -r '.upload_url' | sed 's/{?name,label}//')
  if [[ -z "$UPLOAD_URL" || "$UPLOAD_URL" == "null" ]]; then
    echo "Failed to create release:"
    echo "$RESPONSE"
    exit 6
  fi
  # Upload asset
  curl -sS -X POST -H "Authorization: token ${GITHUB_TOKEN}"     -H "Content-Type: application/zip"     --data-binary @"$ASSET"     "${UPLOAD_URL}?name=$(basename "$ASSET")"
  echo "✅ Release draft created via curl for ${TAG} with asset $(basename "$ASSET")"
else
  # gh CLI path (recommended)
  if ! command -v gh >/dev/null 2>&1; then
    echo "GitHub CLI (gh) not found. Install from https://cli.github.com/ or use --curl mode."
    exit 7
  fi
  gh release create "$TAG" --repo "$REPO" --draft --prerelease     --title "$TAG"     --notes-file "$NOTES_FILE"     "$ASSET"
  echo "✅ Release draft created via gh for ${TAG} with asset $(basename "$ASSET")"
fi
