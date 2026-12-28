function ld_work(kind,part,parts)
% Trains and tests the agents of ld_jobs(kind) and writes one file for each
% into the folder work. Several sessions can share the list: session number
% part of parts takes every parts-th entry. Finished entries are skipped.
here = fileparts(fileparts(mfilename('fullpath')));
folder = fullfile(here,'work');
jobs = ld_jobs(kind);
for i = part:parts:numel(jobs)
    j = jobs(i);  name = [kind '_' j.name];
    if exist(fullfile(folder,[name '.json']),'file'), continue, end
    o = ld_set(ld_settings(j.way,kind),j.take);
    switch kind
        case 'store',   r = store(j,o);
        case 'cracker', r = cracker(j,o);
        case 'reactor', r = reactor(j,o);
    end
    r.group = j.group;  r.way = j.way;  r.gamma = o.gamma;  r.seed = o.seed;
    ld_save(folder,name,r);
    fprintf('%s  %s\n',j.name,j.way);
end
end

function r = store(j,o)
% One agent on simple stores: share from its behaviour and by Theorem 1.
w = ld_set(struct('T',1,'stores',1,'seen',true),j.world);
a = ld_store(w.T,w.stores,w.seen);
began = tic;  [agent,info] = train(j.way,a,o);  r.seconds = toc(began);
b = ld_acts(a,agent,1000 + o.seed);
r.T = w.T;  r.stores = w.stores;  r.seen = w.seen;  r.updates = info.updates;
r.share = b.price/a.P;  r.loss = b.loss;
k = 1:numel(a.D);  r.long = sum(o.gamma.^k.*a.D)/a.P;                    % after long training
S = kept(j.way,o,info.updates,k);
if ~w.seen
    if strcmp(j.way,'ppo'), S = ld_kept('unseen',0,k,o.lambda); else, S = 0*k; end
end
r.expected = sum(o.gamma.^k.*S.*a.D)/a.P;
end

function S = kept(way,o,n,k)
% Table 2 for an agent that saw every state, after n updates.
switch way
    case 'dqn', S = ld_kept('updates',n,k,0);
    case 'td3', S = ld_kept('soft',n,k,o.follow);
    case 'ppo', S = ld_kept('returns',n,k,o.lambda);
end
end

function r = cracker(j,o)
% One agent at the cracking unit: means after the first year, weekly means, last week.
w = ld_set(struct('charged',false,'turn',0),j.world);
a = ld_cracker(o.hold,w.charged,w.turn);
began = tic;  [agent,info] = train(j.way,a,o);  r.seconds = toc(began);
t = ld_cracker_test({agent},8,7*156,1000,2800,w.turn);
r.updates = info.updates;  r.charged = w.charged;  r.hold = o.hold;
y = @(x) mean(reshape(x,7,[]),1);                   % weekly means
r.weeks = struct('share',y(t.share),'metal',y(t.metal),'lost',y(t.lost),'cost',y(t.cost));
r.week = t.hourly(end-167:end)';                    % residue fraction in the last week, %
f = {'share','metal','lost','cost'};
for k = 1:numel(f), r.(f{k}) = mean(r.weeks.(f{k})(53:end)); end          % without the first year
r.top = mean(t.top(365:end));                                             % best residue fraction of the hour, same weather
r.counted = (r.top - r.share)*a.bend/(a.P*a.load/1000);                   % part of the damage that the decisions show
D = ld_periods(a.D,o.hold);  k = 1:numel(D) - 1;
r.expected = (D(1) + sum(o.gamma.^k.*kept(j.way,o,info.updates,k).*D(2:end)))/a.P;
if w.charged, r.expected = 1; end
end

function r = reactor(j,o)
% One agent at the reactor: means after the first year, weekly means, last week.
w = ld_set(struct('charged',false),j.world);
a = ld_reactor(o.hold,0);
if w.charged, s = ld_reactor_steady(a,Inf);  a = ld_reactor(o.hold,s.price); end
began = tic;  [agent,info] = train(j.way,a,o);  r.seconds = toc(began);
t = ld_reactor_test({agent},8,7*156,1000,0.7);
r.updates = info.updates;  r.charged = w.charged;  r.hold = o.hold;
y = @(x) mean(reshape(x,7,[]),1);                   % weekly means
f = {'T','w','active','profit'};
for k = 1:numel(f)
    r.weeks.(f{k}) = y(t.(f{k}));  r.(f{k}) = mean(r.weeks.(f{k})(53:end));      % without the first year
end
r.week = struct('T',t.hourly.T','w',t.hourly.w');                        % last week, hour by hour
end

function [agent,info] = train(way,a,o)
% Training with one of the three methods.
switch way
    case 'dqn', [agent,info] = ld_dqn(a,o);
    case 'td3', [agent,info] = ld_td3(a,o);
    case 'ppo', [agent,info] = ld_ppo(a,o);
end
end
