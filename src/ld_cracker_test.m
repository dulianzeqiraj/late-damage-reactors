function r = ld_cracker_test(rules,copies,days,seed,metal,turn)
% Runs rules or agents in the cracking unit, all in the same weather.
%   rules  cell; an agent of ld_dqn, ld_td3 or ld_ppo, or a structure with the fields
%          cut   distance from the best residue fraction of the hour, percentage points
%          hold  hours for which a decision holds
%   copies  copies of the unit for each rule, with different weather
%   metal   metal on the catalyst at the start, g/t
%   turn    optional: cost of a change of the residue fraction, as in ld_cracker
% The rows of the results are daily means, one column for each rule: residue fraction
% (share), metal, margin lost, late damage and their sum (cost). top is the best fraction
% of the hour, gain its margin. hourly and top_hourly hold the first copy hour by hour.
if nargin < 6, turn = 0; end
a = ld_cracker(1,false,turn);
m = numel(rules);  n = m*copies;  number = ceil((1:n)/copies);
z = ld_seed(2*copies,seed);
[u,z] = ld_rand(z);
s.hour = zeros(1,n);  s.air = repmat(a.weather*ld_normal(u(1:copies)),1,m);  s.metal = metal*ones(1,n);
s.last = a.best*ones(1,n);
r.share = zeros(days,m);  r.lost = r.share;  r.metal = r.share;  v = zeros(1,n);
r.top = zeros(days,1);  r.gain = r.top;  r.hourly = zeros(24*days,m);  r.top_hourly = zeros(24*days,1);
for t = 1:24*days
    for i = 1:m
        if mod(t-1,rules{i}.hold) > 0, continue, end
        j = number == i;  p.hour = s.hour(j);  p.air = s.air(j);  p.metal = s.metal(j);  p.last = s.last(j);
        if isfield(rules{i},'cut') && turn > 0
            v(j) = ld_cracker_follow(a,p,rules{i}.cut);
        elseif isfield(rules{i},'cut')
            v(j) = ahead(a,p,rules{i}.hold) - rules{i}.cut;
        else
            v(j) = ld_rule(rules{i},ld_see(rules{i}.view,p),p);
        end
    end
    v = min(max(v,a.low),a.high);
    [u,z] = ld_rand(z);
    b = ld_cracker_best(a,s);  d = ceil(t/24);
    r.metal(d,:) = r.metal(d,:) + mean(reshape(s.metal,copies,m),1)/24;
    r.share(d,:) = r.share(d,:) + mean(reshape(v,copies,m),1)/24;
    r.lost(d,:) = r.lost(d,:) + mean(reshape(a.bend/2*(b - v).^2 + a.turn/2*(v - s.last).^2,copies,m),1)/24;
    r.top(d) = r.top(d) + mean(b)/24;                                     % best residue fraction of the hour
    r.gain(d) = r.gain(d) + mean(a.bend/2*b.^2)/24;                       % and its margin over a feed without residue
    r.top_hourly(t) = b(1);  r.hourly(t,:) = v((0:m-1)*copies + 1);
    s = ld_cracker_move(a,s,v,repmat(ld_normal(u(1:copies)),1,m));
end
r.late = a.harm*r.metal/1000;
r.cost = r.lost + r.late;
end

function b = ahead(a,s,steps)
% Expected mean of the best residue fraction over the hours for which a decision holds.
b = 0;  air = s.air;
for i = 1:steps
    s.air = a.stay^(i-1)*air;
    b = b + ld_cracker_best(a,s)/steps;  s.hour = s.hour + 1;
end
end
