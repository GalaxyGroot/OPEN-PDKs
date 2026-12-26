#!/bin/sh
# Copy the PDKs to the folder mounted at /out.
set -eu
cd /pdks
case "${1:-}" in
  list) cat VERSIONS.txt; du -sh -- */; exit 0 ;;
  -*|help) echo "docker run --rm -v <folder>:/out open-pdks [list | <pdk>...]"; exit 0 ;;
esac
if ! grep -q ' /out ' /proc/mounts; then
  echo "Name a folder for the PDKs: docker run --rm -v D:/pdks:/out open-pdks" >&2
  exit 2
fi
[ $# -gt 0 ] || set -- sky130A ihp-sg13g2 ihp-sg13cmos5l
for pdk; do
  [ -d "/pdks/$pdk" ] || { echo "There is no PDK $pdk here; try: list" >&2; exit 2; }
done
for pdk; do
  echo "Copying $pdk ..."
  cp -R "/pdks/$pdk" /out/
done
cp VERSIONS.txt /out/
echo "Done."
