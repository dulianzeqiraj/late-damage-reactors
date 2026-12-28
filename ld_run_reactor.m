function ld_run_reactor()
% Section 6.4: reactor with two decisions. Rules without training and agents over three
% years with the same feed. The first year is left out of the means. Profits are in 1000 USD
% per day.
% Input:  work/reactor_*.json, written by ld_work('reactor',part,parts)
% Output: results/reactor.json
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
a = ld_reactor(1,0);  days = 1092;  first = 364;
for name = {'feed','spread','stock','fresh','gain','loss','middle_T','fast','side','decay','energy','range_T','range_w'}
    r.unit.(name{1}) = a.(name{1});
end
s = ld_reactor_steady(a,Inf);  r.price = s.price;  r.life = s.life;
r.excess = largest(a,s.price);                                          % part (d) of Theorem 2 needs a value of at most s.profit
r.look = [-1/24/log(0.99) -1/log(0.99)];                                % days, hourly and daily decisions

% Rules without training: best rules for a discount factor, with and without the charge, and
% decisions for the present hour with a wrong price
b = ld_reactor(1,s.price);  far = 0.99^(1/24);
R = {ld_reactor_best(a,1),ld_reactor_best(a,0.99),ld_reactor_best(a,far),ld_reactor_best(b,0), ...
    ld_reactor_best(b,0.9),ld_reactor_best(b,0.99),ld_reactor_best(b,far)};
name = {'best','usual','far','charged_0','charged_90','charged_99','charged_far'};
r.factor = [0.5 0.75 1.25 1.5 2];
for i = 1:5, R{end+1} = ld_reactor_now(a,r.factor(i)*s.price);  name{end+1} = sprintf('factor_%d',round(100*r.factor(i))); end
t = ld_reactor_test(R,8,days,1000,0.7);  m = @(x) mean(x(first+1:days,:),1);
v = [m(t.T); m(t.w); m(t.active); m(t.profit)];
for i = 1:numel(R)
    r.rules.(name{i}) = struct('T',v(1,i),'w',v(2,i),'active',v(3,i),'profit',v(4,i),'part',v(4,i)/v(4,1));
end
week = @(x) reshape(mean(reshape(x,7,[]),1),days/7,[])';                % weekly means, one row for each rule
r.weeks.name = name(1:4);  f = {'T','w','active','profit'};
for i = 1:4, x = week(t.(f{i}));  r.weeks.(f{i}) = x(1:4,:); end
d = cumsum(t.profit(:,2) - t.profit(:,1));
r.trial.rules = find(d > 0,1,'last') + 1;                               % day on which the best rule has earned more in all
x = t.profit(:,2) - t.profit(:,1);  r.trial.day = find(x > 0,1,'last') + 1;  % and from which it earns more per day

% Agents
r.sets = ld_gather('reactor');  r.agents = sum([r.sets.agents]);  way = {'dqn','td3','ppo'};
for group = {'usual','charged','present','daily','far','mean'}
    u = [];
    for i = 1:3
        if strcmp(group{1},'mean') && i == 3, continue, end
        w = ld_pick(r.sets,group{1},way{i});  u = [u w];
        r.trained.([group{1} '_' way{i}]) = means(w,r.rules.best.profit);
    end
    r.trained.(group{1}) = means(u,r.rules.best.profit);
    w = [u.weeks];
    for i = 1:4
        x = vertcat(w.(f{i}));  r.weekly.(group{1}).(f{i}) = [min(x,[],1); mean(x,1); max(x,[],1)];
    end
end
x = r.weekly.usual.profit(2,:) - r.weekly.charged.profit(2,:);
r.trial.weeks = find(cumsum(x) > 0,1,'last') + 1;                       % week in which the agents with the charge have earned more in all
r.trial.start = mean(x(1:2));                                           % advantage of the usual agents in the first two weeks
ld_save(fullfile(here,'results'),'reactor',r);
end

function r = means(s,best)
% Mean results of a set of agents, or of several sets.
p = [s.profit];
r = struct('agents',numel(p),'profit',mean(p),'low',min(p),'high',max(p),'part',mean(p)/best,'part_low',min(p)/best,'part_high',max(p)/best, ...
    'T',mean([s.T]),'w',mean([s.w]),'active',mean([s.active]),'minutes',mean([s.seconds])/60);
end

function x = largest(a,price)
% Largest profit of a day at the mean feed plus the worth of the change of the activity.
T = linspace(a.range_T(1),a.range_T(2),161);  w = linspace(a.range_w(1),a.range_w(2),281);  active = linspace(0,1,101);
[T,w,active] = ndgrid(T,w,active);  T = T(:)';  w = w(:)';  active = active(:)';
[profit,ageing] = ld_reactor_rates(a,T,w,active,1);
x = max(profit + price*(w/a.stock.*(1 - active) - ageing.*active));
end
