function ld_run_cracker()
% Cracking unit: agents, rules without training and controllers with a short
% horizon, over three years in the same weather. The first year is left out of
% the means. Costs are in 1000 USD per day.
% Input:  work/cracker_*.json, written by ld_work('cracker',part,parts)
% Output: results/cracker.json
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
a = ld_cracker(1,false);  days = 1092;  first = 364;
for name = {'feed','stock','fresh','T','metal','harm','gain','best','warm','day','weather','high'}
    r.unit.(name{1}) = a.(name{1});
end
r.unit.memory = -a.hour/log(a.stay);                                    % days

% Price of the residue, look-ahead times and shares by Theorem 1
distance = a.P*a.load/1000/a.bend;                                      % from the best residue fraction of the hour if all damage counts, percentage points
k = 1:numel(a.D);  D = ld_periods(a.D,24);  n = 1:numel(D) - 1;
r.price = a.P;  r.cut = distance;  r.per_ton = a.harm*1000/a.feed;        % late damage in USD per t of feed for 1000 g/t
r.look.hour = -a.hour/log(0.99);  r.look.day = 24*r.look.hour;            % days
r.look.far = 0.99^(1/24);                                                % discount factor per hour with the look-ahead time of daily decisions
r.share.hour = sum(0.99.^k.*a.D)/a.P;
r.share.day = (D(1) + sum(0.99.^n.*D(2:end)))/a.P;

% Test after which counting all damage looks cheaper, for two constant rules (Eq. (28))
F = 1 - a.keep.^(0:24*days);
r.trial.law = find(cumsum(F)./(1:numel(F)) >= (1 + r.share.hour)/2,1)/24;  % days

% Rules without training. A controller without a cost at the end of its plan
% counts the damage of the later hours of the plan in full and the rest not at all
horizon = [1 7 30 90 180];
r.horizon.days = horizon;  part = cumsum(a.D)/a.P;
r.horizon.share = part(24*horizon - 1);
r.horizon.ninety = find(part >= 0.9,1)/24 + a.hour;                     % days until 90% is counted
multiple = [0.25 0.5 0.75 1.25 1.5 2];
name = {'hour','seen','best','day_seen','day_best'};
cut = [0 r.share.hour 1 r.share.day 1];  lasts = [1 1 1 24 24];
for i = 1:numel(horizon), name{end+1} = sprintf('horizon_%d',horizon(i)); end
for i = 1:numel(multiple), name{end+1} = sprintf('factor_%d',round(100*multiple(i))); end
cut = distance*[cut r.horizon.share multiple];  lasts(end+1:numel(cut)) = 1;
R = cell(1,numel(cut));
for i = 1:numel(cut), R{i} = struct('cut',cut(i),'hold',lasts(i)); end
t = ld_cracker_test(R,8,days,1000,2800);
late = first+1:days;  m = @(x) mean(x(late,:),1);
share = m(t.share);  metal = m(t.metal);  lost = m(t.lost);  damage = m(t.late);
for i = 1:numel(cut)                                                     % the third rule is the best one, also below
    r.rules.(name{i}) = struct('counted',cut(i)/distance,'share',share(i),'metal',metal(i),'lost',lost(i),'late',damage(i), ...
        'total',lost(i) + damage(i),'extra',100*((lost(i) + damage(i))/(lost(3) + damage(3)) - 1));
end
r.gain = m(t.gain);                                                     % margin of the best fraction of the hour over a feed without residue
r.week.top = t.top_hourly(end-167:end)';                                % best fraction of the hour in the last week

% The same unit if a change of the residue fraction from one hour to the next has a cost
turn = 1;  r.linked.step = turn/2*1000/24;                               % USD for a change by one percentage point
x = a.bend/turn;  r.linked.keep = 1 + x/2 - sqrt(x + x^2/4);              % part of the last decision that the best rule keeps
r.linked.lag = -1/log(r.linked.keep);                                    % hours
R = {struct('cut',0,'hold',1),struct('cut',distance*r.share.hour,'hold',1),struct('cut',distance,'hold',1)};
t = ld_cracker_test(R,8,days,1000,2800,turn);  name = {'hour','seen','best'};
share = m(t.share);  metal = m(t.metal);  lost = m(t.lost);  damage = m(t.late);
for i = 1:3
    r.linked.rules.(name{i}) = struct('share',share(i),'metal',metal(i),'lost',lost(i),'late',damage(i), ...
        'total',lost(i) + damage(i),'extra',100*((lost(i) + damage(i))/(lost(3) + damage(3)) - 1));
end

% The planning problem of the controller, solved for two horizons, and with a
% cost of the metal at the end of the plan
s = struct('hour',15,'air',3,'metal',2500);
top = ld_cracker_best(a,s);  long = 24*horizon(1:2);
for i = 1:2
    r.horizon.solved(i) = (top - ld_controller(a,s,long(i),0))/distance;
end
worth = a.harm/1000/24/(1 - a.keep);                                     % late damage of 1 g/t that is on the catalyst
r.horizon.repaired = (top - ld_controller(a,s,long(1),worth))/distance;

% Agents
r.sets = ld_gather('cracker');
r.agents = sum([r.sets.agents]);  way = {'dqn','td3','ppo'};
for group = {'usual','charged','daily','far','linked','linked_charged'}
    u = [ld_pick(r.sets,group{1},'dqn') ld_pick(r.sets,group{1},'td3') ld_pick(r.sets,group{1},'ppo')];
    for i = 1:3, r.trained.([group{1} '_' way{i}]) = ld_unit_means(u(i)); end
    r.trained.(group{1}) = ld_unit_means(u);
    w = [u.weeks];
    r.week.(group{1}) = mean(vertcat(u.week),1);                        % mean of all agents, hour by hour
    r.metal.(group{1}) = [min(vertcat(w.metal),[],1); mean(vertcat(w.metal),1); max(vertcat(w.metal),[],1)];
    r.weekly.(group{1}) = mean(vertcat(w.cost),1);
end
r.saving = 1 - r.trained.charged.total/r.trained.usual.total;
r.saved = r.trained.usual.total - r.trained.charged.total;               % 1000 USD per day
r.saving_ton = 1000*r.saved/a.feed;                                      % USD per t of feed
for i = 1:3
    u = ld_pick(r.sets,'usual',way{i});  g = ld_pick(r.sets,'charged',way{i});
    d = cumsum(mean(u.weeks.cost,1) - mean(g.weeks.cost,1));
    r.trial.weeks(i) = find(d < 0,1,'last') + 1;                        % week in which the usual agents have become the dearer ones
end
d = r.weekly.usual - r.weekly.charged;
r.trial.gap = cumsum(d)./(1:numel(d));                                  % mean difference in tests of 1, 2, ... weeks
part = cumsum(F)./(1:numel(F));  z = part(168*(1:numel(d)));
r.trial.gap_law = a.harm/1000*a.metal*a.load/a.fresh*distance*(1 - r.share.hour)*z - a.bend/2*distance^2*(1 - r.share.hour^2);
r.trial.start = mean(d(1:4));                                           % apparent advantage in the first four weeks

% The same tests if the metal that is on the catalyst at the end is counted as well. By
% Eq. (19) this is the margin lost plus the price of the load, apart from a constant
for group = {'usual','charged'}
    u = [ld_pick(r.sets,group{1},'dqn') ld_pick(r.sets,group{1},'td3') ld_pick(r.sets,group{1},'ppo')];  w = [u.weeks];
    x = vertcat(w.cost) - a.harm/1000*vertcat(w.metal) + a.P*a.load/1000*vertcat(w.share);
    whole.(group{1}) = cumsum(x,2)./(ones(size(x,1),1)*(1:size(x,2)));   % one row for each agent
end
r.trial.whole = mean(whole.usual,1) - mean(whole.charged,1);
r.trial.whole_usual = min(whole.usual(:,1));                            % first week: cheapest usual agent
r.trial.whole_charged = max(whole.charged(:,1));                        % and dearest agent with the charge
ld_save(fullfile(here,'results'),'cracker',r);
end
