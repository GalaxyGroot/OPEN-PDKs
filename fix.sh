#!/bin/bash
# fix.sh <pdks>: the setup files name folders that are only in IIC-OSIC-TOOLS or on the
# computer that built the PDK. Let them find the PDK from where they are.
set -euo pipefail
cd "$1"

here='[file dirname [file dirname [file dirname [file dirname [file normalize [info script]]]]]]'
change() { # <file> <sed command> <text that must be there afterwards>
  sed -i "$2" "$1"
  grep -qF -- "$3" "$1" || { echo "fix.sh: $1 has changed, look at it again" >&2; exit 1; }
}

for pdk in sky130A ihp-sg13g2 ihp-sg13cmos5l; do
  change $pdk/libs.tech/magic/$pdk.magicrc \
    's|^source /foss/.*|# (IIC-OSIC-TOOLS loads its own key bindings here)|' '(IIC-OSIC-TOOLS loads'
done
for file in magic/sky130A.magicrc xcircuit/sky130A.xcircuitrc; do
  change sky130A/libs.tech/$file \
    "s|^\( *\)set PDK_ROOT \$::env(HOME).*|\1set PDK_ROOT $here|" "set PDK_ROOT $here"
done
for pdk in sky130A ihp-sg13g2 ihp-sg13cmos5l; do
  change $pdk/libs.tech/magic/$pdk.tcl "s|^\( *\)set TECHPATH [/\$].*|\1set TECHPATH $here|" \
    "set TECHPATH $here"
done

if grep -rnIE '^[^#]*(/foss/|/home/runner/|::env\(HOME\)/work)' -- */libs.tech/{magic,netgen,ngspice,irsim,xcircuit} \
    2>/dev/null; then
  echo "fix.sh: these lines still name folders of another computer" >&2
  exit 1
fi
