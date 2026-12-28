function s = ld_pick(sets,group,way)
% The set of agents with this group and this way of training.
k = strcmp({sets.group},group) & strcmp({sets.way},way);
s = sets(k);
if numel(s) ~= 1, error('ld_pick: %d sets for %s, %s',numel(s),group,way); end
end
