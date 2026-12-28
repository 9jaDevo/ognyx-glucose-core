#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
flutter_bin=$(readlink -f "$(command -v flutter)")
fonts="$(dirname "$flutter_bin")/cache/artifacts/material_fonts"
mkdir -p fonts
cp "$fonts"/Roboto-{Regular,Medium,Bold}.ttf "$fonts/Roboto_LICENSE.txt" fonts/
flutter pub get --enforce-lockfile
