#!/usr/bin/env bash
# Per-eNB S1-U traffic of one UE, from the eNB-side pcap files.
# Settings can be overridden from the command line (see the examples below).
PREFIX="${PREFIX:-s1u-noop-pcap}"   # pcap files are named <PREFIX>-<node>-<DEV>.pcap
DEV="${DEV:-2}"                     # device number of the S1-U link on the eNB nodes
UE="${UE:-7.0.0.40}"
NODES="${NODES:-4 5 9 10}"          # eNB nodes to plot
SIMTIME="${SIMTIME:-50}"
TAG="${TAG:-speed120}"
OUT="${OUT:-fig_ue40_noop_${TAG}_cells.png}"

command -v tshark  >/dev/null || { echo "tshark not found";  exit 1; }
command -v gnuplot >/dev/null || { echo "gnuplot not found"; exit 1; }

plot_cmd="plot"
sep=""
for n in $NODES; do
  pcap="${PREFIX}-${n}-${DEV}.pcap"
  dat="ue40_enb${n}_${TAG}.dat"
  [ -f "$pcap" ] || { echo "missing file: $pcap"; exit 1; }

  # packets per second (DL+UL) of the UE on this eNB's S1-U link
  tshark -r "$pcap" -Y "ip.addr==${UE}" -T fields -e frame.time_epoch 2>/dev/null \
    | awk -v T="$SIMTIME" '{c[int($1)]++} END{for(s=0;s<=T;s++) print s, (s in c)?c[s]:0}' > "$dat"

  echo "eNB $n: $pcap -> $dat  (total packets: $(awk '{t+=$2} END{print t+0}' "$dat"))"
  plot_cmd="${plot_cmd}${sep} '${dat}' using 1:2 with linespoints title 'S1-U link of eNB ${n}'"
  sep=","
done

gnuplot <<EOF
set terminal pngcairo size 900,400
set output '${OUT}'
set xlabel 'Simulation time (s)'
set ylabel 'Packets per second (DL+UL)'
set key top right
${plot_cmd}
EOF

echo "Wrote ${OUT}"