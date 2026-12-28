function r = ld_check_bounds()
% Limits of the share for a given mean arrival time, on random distributions of the arrival.
%   below   largest excess of the share of a pure delay over the share; it must not be positive
%   above   largest excess of the share over the limit from mean and variance; not positive either
%   closest smallest distance from this limit (it is reached by two arrival times)
%   tank    the same as above for the share of one stirred tank, vessels without dead zones
%   dead    number of the other vessels whose share is larger than that of one stirred tank
z = ld_seed(1,22);  r = struct('below',-Inf,'above',-Inf,'closest',Inf,'tank',-Inf,'dead',0,'vessels',0,'others',0);
for trial = 1:3000
    v = zeros(1,13);
    for i = 1:13, [v(i),z] = ld_rand(z); end
    n = 2 + floor(4*v(13));  p = v(1:n)/sum(v(1:n));  t = 8*v(6+(1:n)).^3;
    if v(12) < 0.2, t(1) = 0; end
    m = sum(p.*t);  s = sum(p.*t.^2)/m^2 - 1;  f = sum(p.*exp(-t));
    r.below = max(r.below,ld_share('delay',m,1) - f);
    gap = ld_share('most',m,1,s) - f;
    r.above = max(r.above,-gap);  r.closest = min(r.closest,gap);
    r = tank(r,p,t);
end
end

function r = tank(r,p,t)
% Is the mean time that is left never larger than the mean time at the inlet?
m = sum(p.*t);  t = sort_with(p,t);  p = t(2,:);  t = t(1,:);  left = zeros(1,numel(t));
for i = 1:numel(t), k = t > t(i) - 1e-12;  left(i) = sum(p(k).*(t(k) - t(i)))/max(sum(p(k)),1e-12); end
after = zeros(1,numel(t) - 1);                              % just after an arrival, the largest values
for i = 1:numel(t) - 1, k = i+1:numel(t);  after(i) = sum(p(k).*(t(k) - t(i)))/sum(p(k)); end
over = sum(p.*exp(-t)) - ld_share('store',m,1);
if all(after <= m)
    r.tank = max(r.tank,over);  r.vessels = r.vessels + 1;
else
    r.dead = r.dead + (over > 0);  r.others = r.others + 1;
end
end

function x = sort_with(p,t)
[t,i] = sort(t);  x = [t; p(i)];
end
