d = load('run1/DlRsrpSinrStats.txt');   % 1 time, 2 cellId, 3 IMSI, 4 RNTI, 5 RSRP, 6 SINR, 7 ccId
printf("raw=%d nan=%d nonpositive=%d inf=%d\n", rows(d), sum(isnan(d(:,6))), sum(d(:,6)<=0), sum(isinf(d(:,6))));
d = d(~isnan(d(:,6)) & d(:,6)>0 & ~isinf(d(:,6)), :);
s = 10*log10(d(:,6));

ss = sort(s); q = @(p) ss(max(1, round(p*numel(ss))));
printf("percentiles 5/25/50/75/95: %.1f %.1f %.1f %.1f %.1f dB\n", q(.05), q(.25), q(.5), q(.75), q(.95));
printf("fraction above 40 dB: %.3f\n", mean(s>40));

% per-UE medians
imsis = unique(d(:,3));
med = arrayfun(@(u) median(s(d(:,3)==u)), imsis);
printf("UEs=%d, per-UE median: min %.1f, median %.1f, max %.1f; UEs with median>40 dB: %d\n", ...
       numel(imsis), min(med), median(med), max(med), sum(med>40));

% UE 7.0.0.40 is IMSI 39 (ports 10039/20039 in the TCP flows); cells = node+1
m = d(:,3)==39; t = floor(d(m,1)); c = d(m,2); x = s(m);
for k = 0:49
  j = (t==k);
  if any(j), printf("%2d cell=%2d medianSINR=%6.1f dB rows=%d\n", k, mode(c(j)), median(x(j)), sum(j));
  else printf("%2d (no rows)\n", k); end
end
