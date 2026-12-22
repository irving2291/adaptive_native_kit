#!/usr/bin/env bash
# Prints the signature list of skills/adaptive-native-kit/references/api.md
# from lib/src/ (constructors, top-level functions and statics). Compare it
# with the reference after changing the public API and update the file:
#   bash tool/api_reference.sh > /tmp/api.txt && diff /tmp/api.txt <(grep '^- `' skills/adaptive-native-kit/references/api.md)
# Enums, extensions and showGlassAlert (nested generics) are kept by hand.
set -euo pipefail
cd "$(dirname "$0")/.."
for f in lib/src/glass_*.dart lib/src/measure_height.dart lib/src/material/m3_*.dart; do
  [ "$f" = lib/src/glass_anchored_card.dart ] && continue
  awk -f tool/api_signatures.awk "$f" |
    grep -v 'RenderMeasureHeight\|nativeEntries\|valueAtPath\|expansionFor\|GlassBarActions.of\|GlassMenuGroup.sizeFor' || true
done
