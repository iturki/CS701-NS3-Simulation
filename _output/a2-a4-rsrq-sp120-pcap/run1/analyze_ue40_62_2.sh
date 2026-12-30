# f=s1u-noop-pcap-62-2.pcap     # use your actual file name
# tshark -r $f -Y "ip.addr==7.0.0.40" -T fields -e frame.time_epoch 2>/dev/null \
 # | awk '{c[int($1)]++} END{for(s=0;s<=50;s++) print s, (s in c)?c[s]:0}' > ue40_all_speed120_noop.dat
# cat ue40_all_speed120_noop.dat


# gnuplot << 'EOF'
# set terminal pngcairo size 900,400
# set output 'fig_ue40_noop_speed120_all.png'
# set xlabel 'Simulation time (s)'
# set ylabel 'Packets per second (DL+UL)'
# set key top right
# plot 'ue40_enb4-noop.dat' using 1:2 with linespoints title 'S1-U link of eNB 4', \
     # 'ue40_enb5-noop.dat' using 1:2 with linespoints title 'S1-U link of eNB 5', \
     # 'ue40_all_speed120_noop.dat'  using 1:2 with lines lw 2 dt 2 title 'All links (S5)'
# EOF


# for f in s1u-noop-pcap-{0..20}-2.pcap; do      # your 120 km/h No-Op prefix
  # n=$(tshark -r $f -Y "ip.addr==7.0.0.40" -T fields -e frame.time_epoch 2>/dev/null | awk '$1>=30' | wc -l)
  # [ "$n" -gt 0 ] && echo "$f packets_after_30s=$n"
# done



tshark -r s1u-noop-pcap-17-2.pcap -Y "ip.addr==7.0.0.40" -T fields -e frame.time_epoch -e ip.src -e ip.dst -E occurrence=l