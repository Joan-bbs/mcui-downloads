#!/usr/bin/env bash
set -euo pipefail
VERSION=1.14.7
TAG="singbox-v$VERSION"
SOURCE_SHA=79c4b0d3ec3b7d7d826c99b429e49bacf399615b
REPO=Joan-bbs/mcui-downloads
UPSTREAM=hurried9326/singbox_v2ray_api
if gh release view "$TAG" --repo "$REPO" --json isDraft --jq '.isDraft' 2>/dev/null | grep -qx false; then
  echo "Release already published: $TAG"
  exit 0
fi
mkdir -p singbox-assets
for arch in amd64 arm64; do
  asset="sing-box-$VERSION-linux-$arch.tar.gz"
  case "$arch" in
    amd64) digest=bd700550020c54963945452d3fd520a32e14e28992c3fbbd084fb7acb62f178b ;;
    arm64) digest=3038e153891f9b10b7802ca04387e8e02b08eaf2d9d2b02a823973b22715dbb9 ;;
  esac
  curl --fail --location --retry 3 "https://github.com/$UPSTREAM/releases/download/v$VERSION/$asset" -o "singbox-assets/$asset"
  printf '%s  %s\n' "$digest" "singbox-assets/$asset" | sha256sum -c -
  tar -tzf "singbox-assets/$asset" | grep -E '(^|/)sing-box$'
done
git clone "https://github.com/$UPSTREAM.git" singbox-source
git -C singbox-source checkout --detach "$SOURCE_SHA"
test "$(git -C singbox-source rev-parse HEAD)" = "$SOURCE_SHA"
# Retain the upstream build workflow, notices and license with the corresponding source.
git -C singbox-source archive --format=tar.gz --prefix="sing-box-$VERSION-source/" HEAD > "singbox-assets/sing-box-$VERSION-source.tar.gz"
git clone https://github.com/SagerNet/sing-box.git singbox-engine-source
git -C singbox-engine-source checkout --detach 36c518d82febfc36a2ce65ab5557ab14948e9afa
git -C singbox-engine-source archive --format=tar.gz --prefix="sing-box-engine-$VERSION/" HEAD > "singbox-assets/sing-box-$VERSION-engine-source.tar.gz"
cp singbox-engine-source/LICENSE singbox-assets/SINGBOX-LICENSE
printf 'Unmodified sing-box %s release binaries mirrored from https://github.com/%s/releases/tag/v%s\nSource commit: %s\nOriginal SHA-256 values are pinned in scripts/publish-singbox.sh.\n' "$VERSION" "$UPSTREAM" "$VERSION" "$SOURCE_SHA" > singbox-assets/PROVENANCE.txt
(cd singbox-assets && sha256sum sing-box-* SINGBOX-LICENSE PROVENANCE.txt > SHA256SUMS)
if ! gh release view "$TAG" --repo "$REPO" >/dev/null 2>&1; then
  gh release create "$TAG" --repo "$REPO" --draft --title "sing-box $VERSION" --notes-file singbox-assets/PROVENANCE.txt
fi
gh release upload "$TAG" singbox-assets/* --repo "$REPO" --clobber
gh release edit "$TAG" --repo "$REPO" --draft=false --latest=false
