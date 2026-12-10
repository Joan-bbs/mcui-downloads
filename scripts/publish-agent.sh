#!/usr/bin/env bash
set -euo pipefail
VERSION=v1.4.0
SOURCE_SHA=30dd297a3e0aca8e3d0700ee4c636bd58bab70e1
REPO=Joan-bbs/mcui-downloads
if gh release view "$VERSION" --repo "$REPO" --json isDraft --jq '.isDraft' 2>/dev/null | grep -qx false; then
  echo "Release already published: $VERSION"
  exit 0
fi
git clone https://github.com/hurried9326/mcui.git agent-source
git -C agent-source checkout --detach "$SOURCE_SHA"
test "$(git -C agent-source rev-parse HEAD)" = "$SOURCE_SHA"
python3 - <<'PY'
from pathlib import Path
root = Path("agent-source")
for path in [root / "go.mod", *root.rglob("*.go")]:
    source = path.read_text()
    path.write_text(source.replace("github.com/hurried9326/mcui", "github.com/Joan-bbs/mcui"))
PY
gofmt -w agent-source/cmd agent-source/internal agent-source/pkg
mkdir -p agent-assets
(
  cd agent-source
  for arch in amd64 arm64; do
    CGO_ENABLED=0 GOOS=linux GOARCH="$arch" go build -trimpath       -ldflags="-s -w -X github.com/Joan-bbs/mcui/internal/agent/tunnel.AgentVersion=$VERSION"       -o "../agent-assets/mcui-agent-linux-$arch" ./cmd/agent
  done
)
test "$(./agent-assets/mcui-agent-linux-amd64 -version)" = "$VERSION"
cat > agent-source/BUILD-AGENT.txt <<EOF2
Source: https://github.com/hurried9326/mcui
Commit: $SOURCE_SHA
Go: 1.26.11
Module/import path changed to github.com/Joan-bbs/mcui and formatted with gofmt.
Build:
CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -trimpath -ldflags="-s -w -X github.com/Joan-bbs/mcui/internal/agent/tunnel.AgentVersion=$VERSION" -o mcui-agent-linux-amd64 ./cmd/agent
For arm64 replace GOARCH=amd64 with GOARCH=arm64.
EOF2
tar --exclude=.git -czf "agent-assets/mcui-agent-source-$VERSION.tar.gz" -C agent-source .
cp agent-source/LICENSE agent-assets/MCUI-LICENSE
printf 'Agent %s; public upstream source commit %s. Built by Joan-bbs; module path migrated.\n' "$VERSION" "$SOURCE_SHA" > agent-assets/PROVENANCE.txt
(cd agent-assets && sha256sum mcui-agent-linux-* mcui-agent-source-* MCUI-LICENSE PROVENANCE.txt > SHA256SUMS)
if ! gh release view "$VERSION" --repo "$REPO" >/dev/null 2>&1; then
  gh release create "$VERSION" --repo "$REPO" --draft --title "MCUI Agent $VERSION" --notes-file agent-assets/PROVENANCE.txt
fi
gh release upload "$VERSION" agent-assets/* --repo "$REPO" --clobber
gh release edit "$VERSION" --repo "$REPO" --draft=false --latest
