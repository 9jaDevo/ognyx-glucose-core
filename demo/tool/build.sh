#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
flutter build web --release --no-pub --no-web-resources-cdn --no-wasm-dry-run --base-href /ognyx-glucose-core/
cp fonts/Roboto_LICENSE.txt build/web/
cp ../LICENSE build/web/LICENSE.txt
test -s build/web/index.html
test -s build/web/main.dart.js
test -s build/web/canvaskit/canvaskit.wasm
if find build/web \( -name '*.map' -o -name '.env*' -o -type l \) | grep .; then
  echo 'Unexpected web build file' >&2
  exit 1
fi
