function s = ld_reactor_hold(a,worth)
% Steady states of the reactor under the rule that looks at the present hour only and pays the
% given worth for lost activity. The fields of a may be rows with one value for each column.
%   number  number of steady states to which the activity returns
%   active, T, w, profit  the one that is reached from a fresh catalyst
%   back  time constant of the return to it after a small disturbance, days
n = numel(worth);  A = linspace(0.01,0.99,99);  up = false(99,n);
for i = 1:99, up(i,:) = rise(a,A(i)*ones(1,n),worth) > 0; end
s.number = sum(up(1:end-1,:) & ~up(2:end,:),1) + ~up(1,:) + up(end,:);
low = zeros(1,n);  high = ones(1,n);
for j = 1:n                                        % highest activity at which the catalyst still gains
    i = find(up(:,j),1,'last');
    if isempty(i), high(j) = A(1); elseif i < 99, low(j) = A(i);  high(j) = A(i+1); else, low(j) = A(i); end
end
for i = 1:30
    active = (low + high)/2;  k = rise(a,active,worth) > 0;
    low(k) = active(k);  high(~k) = active(~k);
end
[~,s.T,s.w] = rise(a,active,worth);
s.active = active;  s.profit = ld_reactor_rates(a,s.T,s.w,active,1);
h = 2e-3;  s.back = 2*h./(rise(a,active - h,worth) - rise(a,active + h,worth));
end

function [d,T,w] = rise(a,active,worth)
% Change of the activity per day.
[T,w] = ld_reactor_choice(a,active,worth,ones(size(active)));
[~,ageing] = ld_reactor_rates(a,T,w,active,1);
d = w./a.stock.*(1 - active) - ageing.*active;
end
