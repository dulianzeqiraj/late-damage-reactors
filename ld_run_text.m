function ld_run_text()
% Numbers of the text that are derived from the results of the other programs.
% Input:  all other files in the folder results
% Output: results/text_values.json
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
read = @(name) ld_load(fullfile(here,'results'),name);
s = read('steady');  c = read('cracker');  t = read('theory');  m = read('store');
q = read('tracer');  a = read('reactor');  v = read('survey');
hour = c.look.hour;  day = c.look.day;                                 % look-ahead times of hourly and daily decisions, days

% Examples of Sections 2 to 4
r.example.share = ld_share('store',s.best.life,hour);
r.example.spread = 0.3;                                                % variance of the times in Fig. 2b, mean 1
r.example.run = 3;                                                     % years until a fixed bed is renewed
x = r.example.run*365.25./[hour day];  x = 2*(x - 1 + exp(-x))./x.^2;    % loads spread evenly over this time
r.example.run_hour = x(1);  r.example.run_day = x(2);
r.example.missed = 1 - [ld_share('store',1,1) ld_share('delay',1,1)];  % outlet of a stirred tank and of plug flow, Da = 1
r.example.pass = 0.25;  r.example.purge = 0.02;                        % loop: time of a pass in days, part that leaves with each pass
r.example.loop = r.example.pass/r.example.purge;                       % mean time in the loop, days
r.example.share_pass = ld_share('store',r.example.pass,hour);
r.example.share_loop = ld_share('loop',r.example.pass,hour,r.example.purge);
r.example.plan = log(10);                                              % residence times until a plan counts 90 per cent
r.example.copies = 60*24;                                              % hours in 60 days
r.bounds.all = t.bounds.vessels + t.bounds.others;

% Simple stores
w = m.sets;  mean_of = @(k) mean(vertcat(w(k).share));
one = @(group,way,T) find(strcmp({w.group},group) & strcmp({w.way},way) & [w.T] == T);
k = strcmp({w.group},'one');
r.simple.top = mean_of(k & [w.T] == 1);  r.simple.bottom = mean_of(k & [w.T] == 64);
k = one('updates','dqn',8);  [~,i] = min([w(k).updates]);
r.simple.few_updates = w(k(i)).updates;  r.simple.few = mean_of(k(i));
r.simple.enough = mean_of(one('one','dqn',8));
k = find(strcmp({w.group},'unseen') & strcmp({w.way},'dqn'));
r.simple.unseen = max(arrayfun(@(i) mean(w(i).share),k));
gap = arrayfun(@(i) mean(i.share) - i.expected,w(:)');  [r.simple.worst,i] = max(abs(gap));
r.simple.worst_look = -1/24/log(w(i).gamma);  r.simple.worst_gamma = w(i).gamma;
k = strcmp({w.group},'unseen') & strcmp({w.way},'ppo') & [w.T] == 2;
r.simple.unseen_ppo = mean(w(k).share);  r.simple.unseen_theory = w(k).expected;
r.simple.loss_gap = mean([m.dqn.loss_gap(1) m.td3.loss_gap(1) m.ppo.loss_gap(1)]);

% Tracer curves: largest differences from the four formulas
r.tracer.points = numel(q.share);
r.tracer.axial = max(q.axial(2,:));  r.tracer.tanks = max(q.tanks(2,:));
r.tracer.relative = [max(q.relative(q.Da <= 2)) q.relative(q.Da == 4) q.relative(q.Da == 8)];
k = q.Da == 4;  r.tracer.small = median(q.share(k,:));                 % median share for this ratio
r.tracer.plug = max(q.plug);  r.tracer.tank = max(q.tank);

% Cracking unit
for name = fieldnames(c.trained)'
    if strncmp(name{1},'linked',6), low = c.linked.rules.best.total; else, low = c.rules.best.total; end
    r.plant.extra.(name{1}) = 100*(c.trained.(name{1}).total/low - 1);  % cost above the best rule in per cent
end
r.plant.given = c.trained.charged.lost - c.trained.usual.lost;         % margin given up with the charge, 1000 USD per day
r.plant.avoided = c.trained.usual.late - c.trained.charged.late;       % late damage avoided
r.plant.turn_low = min(c.trial.weeks);  r.plant.turn_high = max(c.trial.weeks);
r.plant.law_weeks = c.trial.law/7;                                     % the same by Eq. (28)
r.plant.whole_gap = c.trial.whole_usual - c.trial.whole_charged;       % first week with the metal that is left: closest agents of the two groups
r.plant.level = 2800;                                                  % metal on the catalyst, g/t
r.plant.catalyst = c.unit.harm*r.plant.level/c.unit.fresh;             % USD per t of fresh catalyst
r.plant.quoted = 100*round([3000 4000]/0.90718474/100);                % USD per t, from USD per short ton

% Reactor
u = a.unit;
r.reactor = struct('gain',1000*u.gain,'loss',1000*u.loss,'c0',1000*u.fresh(1),'c1',1000*u.fresh(2));  % USD per t
r.reactor.ton = s.best.price/u.stock;                                  % worth of full activity, 1000 USD per t of catalyst
r.reactor.far = 0.99^(1/24);  r.reactor.stay = u.stock/s.best.w;          % days for which a particle stays
p = [a.rules.charged_0.profit a.rules.charged_90.profit a.rules.charged_99.profit a.rules.charged_far.profit];
r.reactor.scarce = s.usual.price/s.best.price;  r.reactor.acts = s.usual.worth/s.best.price;  % price at the state of the usual agent, and the one it acts on
r.reactor.rules_gap = (max(p) - min(p))/a.rules.best.profit;
r.reactor.fresh = a.rules.best.w/a.trained.usual.w;                      % best amount of fresh catalyst over the usual one
r.reactor.aged = a.rules.best.active/a.trained.usual.active;              % best mean activity over the usual one
r.reactor.daily_active = a.rules.best.active - a.trained.daily.active;

% Steady state against the look-ahead time
y = s.curve;  best = s.best.profit;
r.curve.least = max(y.look(y.w < u.range_w(1) + 1e-6));                % longest time with the smallest amount of catalyst
r.curve.short = y.profit(1)/best;
r.curve.near = interp1(y.look,y.profit,[3 7])/best;                    % on both sides of the usual look-ahead time
[~,i] = max(y.T);  r.curve.hot = y.look(i);
i = find(y.profit > 0.99*best,1);
r.curve.good = interp1(y.profit(i-1:i),y.look(i-1:i),0.99*best);
r.curve.factor = exp(-1/24/r.curve.good);                              % discount factor of hourly decisions with this time

% Reactors with random data
x = s.sweep;  f = {'fast','side','decay','stock'};
for i = 1:4, r.sweep.(f{i}) = x.range.(f{i}); end
r.sweep.gain = 1000*x.range.gain;  r.sweep.loss_range = 1000*x.range.loss;
r.sweep.c0 = 1000*x.range.c0;  r.sweep.c1 = 1000*x.range.c1;
r.sweep.energy_B = x.range.energy_B;  r.sweep.energy_C = x.range.energy_C;  r.sweep.energy_d = x.range.energy_d;
k = [x.range.fast x.range.side x.range.decay x.range.stock x.range.gain x.range.loss x.range.c0 x.range.c1];
r.sweep.range_low = min(k(2,:)./k(1,:));  r.sweep.range_high = max(k(2,:)./k(1,:));
r.sweep.usual = median(x.usual);  r.sweep.daily = median(x.daily);  r.sweep.charged = min(x.charged);
r.sweep.loss = sum(x.usual < 0);  r.sweep.less = median(x.less);  r.sweep.less_all = sum(x.less < 1);
r.sweep.daily_low = sum(x.daily < 0.95);  r.sweep.limit = sum(x.limit);
y = x.local;  r.sweep.back_low = min(y.number);  r.sweep.back_high = max(y.number);
r.sweep.checked = sum(y.convex & y.strict & y.held);         % reactors with all conditions of Theorem 2(c)
r.sweep.cold = ld_quantile(x.hotter,0.05);  r.sweep.hot = ld_quantile(x.hotter,0.95);

% Wrong prices and wrong models
at = @(z) interp1(s.wrong.factor,s.wrong.profit,z)/best;
r.wrong = struct('half',at(0.5),'low',at(0.75),'high',at(1.25),'twice',at(2),'top',max(s.wrong.factor));
x = s.model;
r.model = struct('charged',mean(x.charged),'charged_most',max(x.charged),'points',mean(x.points), ...
    'points_most',max(x.points),'better',mean(x.charged < x.points));

% Settings of the training (Table B.1)
r.training.gamma = 0.99;  r.training.units = 64;  way = {'dqn','td3','ppo'};
for i = 1:3
    o = ld_settings(way{i},'store');
    b = struct('copies',o.copies,'length',o.length,'rate',o.rate,'critic',i*o.rate);  % the critics of TD3 and PPO learn two and three times as fast
    if i < 3, b.steps = o.steps;  b.updates = w(one('one',way{i},8)).updates; end
    if i == 1, b.every = o.every; end
    if i == 2, b.follow = o.follow;  b.noise = o.noise; end
    if i == 3, b.lambda = o.lambda;  b.noise = o.noise;  b.rounds = o.rounds;  b.length = 128*o.rounds; end
    r.training.(way{i}) = b;
end
j = ld_jobs('reactor');                                                % longer training at the reactor, against the usual one
for i = 1:3
    k = find(strcmp({j.group},'far') & strcmp({j.way},way{i}),1);  o = ld_settings(way{i},'reactor');
    if i == 3, r.training.longer(i) = j(k).take.rounds/o.rounds; else, r.training.longer(i) = j(k).take.length/o.length; end
end
k = [vertcat(m.sets.seconds); vertcat(c.sets.seconds); vertcat(a.sets.seconds)];
r.training.minutes = [min(k) max(k)]/60;                               % shortest and longest training of all agents

% Published settings
r.survey.low = v.low*1440;  r.survey.median = v.median*24;             % minutes, hours
k = v.reactor < 0.1;  r.survey.worst = min(v.profit(k));  r.survey.last = max(v.profit(k));
for i = 1:numel(v.look)
    x = v.look(i);  name = 'days';
    if x < 1, x = 24*x;  name = 'h'; end
    if strcmp(name,'h') && x < 1, x = 60*x;  name = 'min'; end
    r.survey.show(i) = struct('value',x,'unit',name);
end
ld_save(fullfile(here,'results'),'text_values',r);
end
