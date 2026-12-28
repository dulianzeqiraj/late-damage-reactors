function ld_run_steady()
% Sections 6.4 and 6.5: steady states of the reactor for agents without learning errors, 500 other
% reactors, wrong prices and prices from a wrong model.
% Output: results/steady.json
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'src'));
a = ld_reactor(1,0);
near = -1/24/log(0.99);  far = -1/log(0.99);              % look-ahead time of hourly and daily decisions, days
r.curve = ld_reactor_steady(a,logspace(-1,3.5,55));  r.curve.look = logspace(-1,3.5,55);
r.best = ld_reactor_steady(a,Inf);  r.usual = ld_reactor_steady(a,near);  r.daily = ld_reactor_steady(a,far);
r.look = [near far];  p = r.best.price;
f = linspace(0,3,61);  s = ld_reactor_hold(a,f*p);        % price wrong by a factor, decisions for the present hour
r.wrong = struct('factor',f,'profit',s.profit,'T',s.T,'w',s.w,'active',s.active,'number',s.number);
s = ld_reactor_hold(a,p);  r.back = struct('days',s.back,'number',1 - a.hour/s.back);  % return to the best state; Eq. (20) for steps of an hour
r.local = ld_reactor_local(a,r.best.T,r.best.w,r.best.active,p);     % the other conditions of Theorem 2(c)
r.sweep = sweep(500,near,far);
r.model = model(a,r.best,500);
ld_save(fullfile(here,'results'),'steady',r);
end

function r = sweep(n,near,far)
% Reactors with random data; only those that earn money at their best steady state count.
z = ld_seed(1,41);  a = ld_reactor(1,0);  m = 2*n;
r.range = struct('fast',[1 10],'side',[0.02 0.3],'decay',[0.002 0.05],'energy_B',[50 130],'energy_C',[150 280], ...
    'energy_d',[30 150],'gain',[0.05 0.3],'loss',[0.02 0.3],'stock',[50 300],'c0',[2 15],'c1',[0.3 3]);
name = fieldnames(r.range)';                              % units as in ld_reactor
for i = 1:numel(name), k = r.range.(name{i});  [x.(name{i}),z] = ld_random(m,k(1),k(2),z); end
for i = {'fast','side','decay','gain','loss','stock'}, a.(i{1}) = x.(i{1}); end
a.energy = [x.energy_B; x.energy_C; x.energy_d];  a.fresh = [x.c0; x.c1];
best = ld_reactor_steady(a,Inf*ones(1,m));  k = find(best.profit > 0);  r.tried = k(n);  k = k(1:n);
f = {'fast','side','decay','gain','loss','stock'};
for i = 1:6, a.(f{i}) = a.(f{i})(k); end
a.energy = a.energy(:,k);  a.fresh = a.fresh(:,k);
best = ld_reactor_steady(a,Inf*ones(1,n));  usual = ld_reactor_steady(a,near*ones(1,n));
daily = ld_reactor_steady(a,far*ones(1,n));  paid = ld_reactor_hold(a,best.price);
r.profit = best.profit;  r.life = best.life;  r.price = best.price;  r.w = best.w;  r.T = best.T;  r.active = best.active;
r.usual = usual.profit./best.profit;  r.daily = daily.profit./best.profit;  r.charged = paid.profit./best.profit;
r.limit = best.T < a.range_T(1) + 0.01 | best.T > a.range_T(2) - 0.01 | best.w < a.range_w(1) + 1e-6 | best.w > a.range_w(2) - 1e-6;
s = ld_reactor_local(a,best.T,best.w,best.active,best.price);  % conditions of Theorem 2(c) at the best steady states
r.local = struct('number',s.number,'convex',s.convex,'strict',s.strict,'held',s.held,'free',s.free,'slope',max(abs(s.slope),[],2));
r.hotter = usual.T - best.T;  r.less = usual.w./best.w;  r.number = paid.number;  r.share = usual.share;
end

function r = model(a,best,n)
% Price and set points from a model with wrong rate constants (standard deviation 20 per cent)
% and activation energies (10 per cent), used at the true reactor.
z = ld_seed(6,42);  e = zeros(6,n);
for i = 1:n, [u,z] = ld_rand(z);  e(:,i) = ld_normal(u'); end
b = a;  e = max(min(e,2.5),-2.5);
b.fast = a.fast*(1 + 0.2*e(1,:));  b.side = a.side*(1 + 0.2*e(2,:));  b.decay = a.decay*(1 + 0.2*e(3,:));
b.energy = a.energy.*(1 + 0.1*e(4:6,:));
s = ld_reactor_steady(b,Inf*ones(1,n));
paid = ld_reactor_hold(a,s.price);  r.price = s.price;  r.number = paid.number;
r.charged = 1 - paid.profit/best.profit;                   % part of the best profit that is lost
[~,ageing] = ld_reactor_rates(a,s.T,s.w,1,1);              % the same temperature and exchange at the true reactor
active = s.w/a.stock./(s.w/a.stock + ageing);
r.points = 1 - ld_reactor_rates(a,s.T,s.w,active,1)/best.profit;
end
