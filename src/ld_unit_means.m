function r = ld_unit_means(s)
% Mean results of a set of agents at the cracking unit, or of several sets, with the
% lowest and highest total cost and share.
total = [s.cost];
r = struct('total',mean(total),'low',min(total),'high',max(total), ...
    'share',mean([s.share]),'metal',mean([s.metal]),'lost',mean([s.lost]));
r.late = r.total - r.lost;
r.counted = mean([s.counted]);  r.counted_low = min([s.counted]);  r.counted_high = max([s.counted]);
r.expected = mean([s.expected]);
end
