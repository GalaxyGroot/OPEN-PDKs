#!/bin/bash
# collect.sh <from> <to>: copy the three PDKs whole. Links are copied as files, because
# Windows folders cannot hold them.
set -euo pipefail
from=$1 to=$2
mkdir -p "$to"
for pdk in sky130A ihp-sg13g2 ihp-sg13cmos5l; do
  cp -rL --no-preserve=ownership "$from/$pdk" "$to/$pdk"
done
chmod -R u+rwX,go+rX "$to"

# where the files come from
{
  echo "sky130A         $(cat "$from/sky130A/SOURCES")"
  echo "ihp-sg13g2      IHP-Open-PDK $(cat "$from/ihp-sg13g2/COMMIT")"
  echo "ihp-sg13cmos5l  IHP-Open-PDK $(cat "$from/ihp-sg13cmos5l/COMMIT")"
} > "$to/VERSIONS.txt"
