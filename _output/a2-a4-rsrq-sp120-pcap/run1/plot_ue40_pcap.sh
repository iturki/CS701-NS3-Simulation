for n in 4 5; do
  tshark -r s1u-noop-pcap-$n-2.pcap -Y "ip.addr==7.0.0.40" -T fields -e frame.time_epoch 2>/dev/null \
   | awk '{c[int($1)]++} END{for(s=0;s<=50;s++) print s, (s in c)?c[s]:0}' > ue40_enb$n-noop.dat
done

gnuplot << 'EOF'
set terminal pngcairo size 900,400
set output 'ue40_s1u_noop_pcap.png'
set xlabel 'Simulation time (s)'
set ylabel 'Packets per second (DL+UL)'
set key top right
plot 'ue40_enb4-noop.dat' using 1:2 with linespoints title 'S1-U link of eNB 4', \
     'ue40_enb5-noop.dat' using 1:2 with linespoints title 'S1-U link of eNB 5'
EOF