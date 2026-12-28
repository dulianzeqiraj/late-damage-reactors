function r = ld_reactor_test(rules,copies,days,seed,active,change)
% Runs rules or agents in the reactor, all with the same feed.
%   rules   cell with structures for ld_rule; hold is the number of hours for which a decision holds
%   copies  copies of the reactor for each rule, with different feeds
%   active  activity of the catalyst at the start
%   change  optional: other values of the reactor, as in ld_reactor
% The rows of the results are daily means, one column for each rule: temperature T, exchange w,
% activity and profit. hourly holds the first copy in the last week.
if nargin < 6, change = struct(); end
a = ld_reactor(1,0,change);
m = numel(rules);  n = m*copies;  number = ceil((1:n)/copies);
z = ld_seed(copies,seed);  [u,z] = ld_rand(z);
s.feed = repmat(ld_normal(u),1,m);  s.active = active*ones(1,n);
v = zeros(2,n);  f = {'T','w','active','profit'};
for i = 1:4, r.(f{i}) = zeros(days,m); end
r.hourly.T = zeros(168,m);  r.hourly.w = zeros(168,m);  r.hourly.feed = zeros(168,1);
for t = 1:24*days
    for i = 1:m
        if mod(t-1,rules{i}.hold) > 0, continue, end
        j = number == i;  p.feed = s.feed(j);  p.active = s.active(j);
        x = [];
        if isfield(rules{i},'view'), x = ld_see(rules{i}.view,p); end
        y = ld_rule(rules{i},x,p);
        if any(strcmp(rules{i}.type,{'level','direct'})), [T,w] = ld_reactor_scale(a,y);  y = [T; w]; end
        v(:,j) = y;
    end
    [profit,ageing] = ld_reactor_rates(a,v(1,:),v(2,:),s.active,1 + a.spread*s.feed);
    d = ceil(t/24);  g = {v(1,:),v(2,:),s.active,profit};
    for i = 1:4, r.(f{i})(d,:) = r.(f{i})(d,:) + mean(reshape(g{i},copies,m),1)/24; end
    k = t - 24*days + 168;
    if k > 0
        j = (0:m-1)*copies + 1;
        r.hourly.T(k,:) = v(1,j);  r.hourly.w(k,:) = v(2,j);  r.hourly.feed(k) = 1 + a.spread*s.feed(1);
    end
    s.active = ld_reactor_next(a,ageing,v(2,:),s.active);
    [u,z] = ld_rand(z);
    s.feed = max(min(a.stay*s.feed + sqrt(1 - a.stay^2)*repmat(ld_normal(u),1,m),4),-4);
end
end
