#!/bin/bash
# Simulate an inverter of each PDK. Runs in the asic-tools image, see README.md.
set -u
cd /tmp
bad=0
for t in "sky130 1.8" "sg13g2 1.2" "sg13cmos5l 1.2"; do
  read -r name supply <<< "$t"
  out=$(ngspice -b "/test/$name.cir" 2>&1)
  low=$(awk '$1 == "y_low" {print $3}' <<< "$out")
  high=$(awk '$1 == "y_high" {print $3}' <<< "$out")
  if awk -v l="${low:-9}" -v h="${high:-0}" -v s="$supply" \
      'BEGIN {exit !(l < 0.01 && h > s - 0.01 && h < s + 0.01)}'; then
    echo "ok    $name: output $low V and $high V"
  else
    echo "WRONG $name"; tail -5 <<< "$out"; bad=1
  fi
done
exit $bad
