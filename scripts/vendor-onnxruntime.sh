#!/bin/bash
# microsoft/onnxruntime-swift-package-manager returns 404 since 2026-11-17 and
# download.onnxruntime.ai serves a mismatched TLS certificate. Use a mirror of the
# exact pinned commit (git hash = same content) and a mirror of the pod archives.
# SwiftPM still verifies the official SHA-256 checksums, so the binaries are unchanged.
set -euo pipefail
cd "$(dirname "$0")/.."
REV=b7fb7f7dea8a2469e6335d95a61b8f36d0dc83b2
DEST=Vendor/onnxruntime-swift-package-manager
MIRROR=https://github.com/BasedHardware/omi/releases/download/desktop-build-deps-onnx-1.24.2-extensions-0.13.0
if [ ! -d "$DEST" ]; then
  git clone -q https://github.com/Take-Agency/onnxruntime-swift-package-manager.git "$DEST"
  git -C "$DEST" checkout -q "$REV"
fi
[ "$(git -C "$DEST" rev-parse HEAD)" = "$REV" ] || { echo "onnxruntime mirror is not at $REV" >&2; exit 1; }
sed -i '' "s#https://download.onnxruntime.ai/#$MIRROR/#g" "$DEST/Package.swift"
grep -q 'f7100a992d2a8135168c8afd831e6a58b465349101982aa58b3e11d36e600b54' "$DEST/Package.swift"
sed -i '' 's#\.package(url: "https://github.com/microsoft/onnxruntime-swift-package-manager", exact: "1.24.2")#.package(path: "../Vendor/onnxruntime-swift-package-manager")#' BitChordKit/Package.swift
grep -q 'Vendor/onnxruntime-swift-package-manager' BitChordKit/Package.swift
python3 - <<'P'
import json
p='BitChordKit/Package.resolved'
d=json.load(open(p))
d['pins']=[x for x in d['pins'] if x['identity']!='onnxruntime-swift-package-manager']
open(p,'w').write(json.dumps(d,indent=2)+'\n')
P
echo "onnxruntime vendored at $REV"
