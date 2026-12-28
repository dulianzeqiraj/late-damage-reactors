function ld_run_store()
% Section 6.1: agents trained on simple stores. Share of the late damage that they count, against
% Theorem 1, and extra cost. Every set has the same settings and three to five agents.
%   gap, loss_gap  mean and largest difference of the sets from the formula
% Input:  work/store_*.json, written by ld_work('store',part,parts)
% Output: results/store.json
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
r.sets = ld_gather('store');
law = [r.sets.expected];  group = {r.sets.group};  way = {r.sets.way};
got = arrayfun(@(s) mean(s.share),r.sets);
loss = arrayfun(@(s) mean(s.loss),r.sets);
r.agents = sum([r.sets.agents]);  r.number = numel(r.sets);
r.near = sum(abs(got - law) < 0.05);
names = {'dqn','td3','ppo'};                        % agents that saw every state, by method
for i = 1:3
    k = strcmp(group,'one') & strcmp(way,names{i});
    b.gap = [mean(abs(got(k) - law(k))) max(abs(got(k) - law(k)))];
    b.loss_gap = [mean(abs(loss(k) - (1 - law(k)).^2)) max(abs(loss(k) - (1 - law(k)).^2))];
    r.(names{i}) = b;
end
ld_save(fullfile(here,'results'),'store',r);
end
