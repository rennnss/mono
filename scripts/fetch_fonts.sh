#!/bin/bash
# Fetch the OFL-licensed fonts used by the UI (Silkscreen, UnifrakturMaguntia).
# Run once before building (CI does this automatically). Fonts land in Walkman/Fonts/.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p Walkman/Fonts
base=https://raw.githubusercontent.com/google/fonts/main
curl -fSL --retry 3 -o Walkman/Fonts/Silkscreen-Regular.ttf         "$base/ofl/silkscreen/Silkscreen-Regular.ttf"
curl -fSL --retry 3 -o Walkman/Fonts/Silkscreen-Bold.ttf            "$base/ofl/silkscreen/Silkscreen-Bold.ttf"
curl -fSL --retry 3 -o Walkman/Fonts/UnifrakturMaguntia-Regular.ttf "$base/ofl/unifrakturmaguntia/UnifrakturMaguntia-Regular.ttf"
echo "Fonts fetched into Walkman/Fonts/"
