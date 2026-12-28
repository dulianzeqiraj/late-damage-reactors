function [T,w] = ld_reactor_choice(a,active,worth,feed)
% Best temperature and exchange of the moment if a unit of activity has the given worth.
% The profit minus the worth of the lost activity is largest there. All inputs are rows.
n = numel(active);
w = min(max((worth.*(1 - active)./a.stock - a.fresh(1,:))./(2*a.fresh(2,:)),a.range_w(1)),a.range_w(2));
value = @(T) gain(a,T,active,worth,feed);
points = linspace(a.range_T(1),a.range_T(2),41);  V = zeros(41,n);
for i = 1:41, V(i,:) = value(points(i)*ones(1,n)); end
[~,i] = max(V,[],1);
low = points(max(i - 1,1));  high = points(min(i + 1,41));  r = (sqrt(5) - 1)/2;
for i = 1:24                                       % golden section
    x = high - r*(high - low);  y = low + r*(high - low);
    left = value(x) > value(y);
    high(left) = y(left);  low(~left) = x(~left);
end
T = (low + high)/2;
end

function v = gain(a,T,active,worth,feed)
[v,ageing] = ld_reactor_rates(a,T,0,active,feed);
v = v - worth.*ageing.*active;
end
