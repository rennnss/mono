#!/bin/bash
# Fetch the OFL-licensed fonts used by the UI (Silkscreen, UnifrakturMaguntia).
# Run once before building (CI does this automatically). Fonts land in Walkman/Fonts/.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p Walkman/Fonts
base=https://raw.githubusercontent.com/google/fonts/main
curl -fSL --retry 3 -o Walkman/Fonts/Silkscreen-Regular.ttf         "$base/ofl/silkscreen/Silkscreen-Regular.ttf"
curl -fSL --retry 3 -o Walkman/Fonts/Silkscreen-Bold.ttf            "$base/ofl/silkscreen/Silkscreen-Bold.ttf"
curl -fSL --retry 3 -o Walkman/Fonts/UnifrakturMaguntia-Book.ttf     "$base/ofl/unifrakturmaguntia/UnifrakturMaguntia-Book.ttf"

# Fail fast if any download is an HTML error page rather than a TrueType font.
python3 - <<'PY'
from pathlib import Path
for path in ['Walkman/Fonts/Silkscreen-Regular.ttf', 'Walkman/Fonts/Silkscreen-Bold.ttf', 'Walkman/Fonts/UnifrakturMaguntia-Book.ttf']:
    path = Path(path)
    head = path.read_bytes()[:4]
    if head not in (b'\x00\x01\x00\x00', b'OTTO', b'true'):
        raise SystemExit(f'{path} does not look like a font file')
PY
echo "Fonts fetched into Walkman/Fonts/"
