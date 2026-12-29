#!/usr/bin/env bash
# Upload direct APK + latest.json to GitHub Release tag direct-latest.
# Artifact name includes the app version: ag-hymns-direct_vX.Y.Z.apk
set -euo pipefail

# Always publish to the public APK repo — never the private source repo.
REPO="${APK_GITHUB_REPOSITORY:-paul-mbou/ag-hymns-apk}"
TAG="direct-latest"

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
if [[ -n "${GITHUB_WORKSPACE:-}" ]]; then
  ROOT="$GITHUB_WORKSPACE"
fi

APK_SRC="${ROOT}/build/app/outputs/flutter-apk/app-direct-release.apk"

if [[ -n "${APK_GITHUB_TOKEN:-${GITHUB_TOKEN:-}}" ]]; then
  export GH_TOKEN="${APK_GITHUB_TOKEN:-${GITHUB_TOKEN:-}}"
fi

cd "$ROOT"

VERSION_LINE=$(grep '^version:' pubspec.yaml | awk '{print $2}')
VERSION_NAME="${VERSION_LINE%%+*}"
VERSION_CODE="${VERSION_LINE##*+}"
ASSET_NAME="ag-hymns-direct_v${VERSION_NAME}.apk"
STABLE_URL="https://github.com/${REPO}/releases/download/${TAG}/${ASSET_NAME}"

if [[ ! -f "$APK_SRC" ]]; then
  echo "APK introuvable: $APK_SRC"
  echo "Lance d'abord: flutter build apk --release --flavor direct"
  exit 1
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

cp "$APK_SRC" "${TMP_DIR}/${ASSET_NAME}"
SHA=$(shasum -a 256 "${TMP_DIR}/${ASSET_NAME}" | awk '{print $1}')

printf '{"versionName":"%s","versionCode":%s,"apkUrl":"%s","sha256":"%s"}\n' \
  "$VERSION_NAME" "$VERSION_CODE" "$STABLE_URL" "$SHA" > "${TMP_DIR}/latest.json"

echo "latest.json:"
cat "${TMP_DIR}/latest.json"

NOTES="AG Hymns Direct APK ${VERSION_NAME}+${VERSION_CODE}

Stable download (starts immediately):
${STABLE_URL}"

if gh release view "$TAG" --repo "$REPO" >/dev/null 2>&1; then
  # Drop the legacy unversioned asset name if it still exists on the release.
  gh release delete-asset "$TAG" "ag-hymns-direct.apk" \
    --repo "$REPO" --yes 2>/dev/null || true
  gh release upload "$TAG" "${TMP_DIR}/${ASSET_NAME}" "${TMP_DIR}/latest.json" \
    --repo "$REPO" \
    --clobber
  gh release edit "$TAG" \
    --repo "$REPO" \
    --title "AG Hymns Direct (latest)" \
    --notes "$NOTES"
else
  gh release create "$TAG" \
    "${TMP_DIR}/${ASSET_NAME}" \
    "${TMP_DIR}/latest.json" \
    --repo "$REPO" \
    --title "AG Hymns Direct (latest)" \
    --notes "$NOTES"
fi

echo "OK — téléchargement direct:"
echo "$STABLE_URL"
