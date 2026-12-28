function s = ld_reactor_steady(a,Tg)
% Steady state at which an agent without learning errors keeps the reactor at the mean feed.
%   Tg  look-ahead time in days, one for each column; Inf gives the best steady state
% The fields of a may be rows with one value for each column of Tg.
n = numel(Tg);  low = 1e-4*ones(1,n);  high = ones(1,n);
for i = 1:28
    active = (low + high)/2;
    [T,w] = policy(a,active,Tg);
    [~,ageing] = ld_reactor_rates(a,T,w,active,1);
    up = w./a.stock.*(1 - active) > ageing.*active;  % the activity would still rise
    low(up) = active(up);  high(~up) = active(~up);
end
[T,w,worth] = policy(a,active,Tg);
[s.profit,~,yield] = ld_reactor_rates(a,T,w,active,1);
s.T = T;  s.w = w;  s.active = active;  s.worth = worth;  s.product = yield(1,:);  s.waste = yield(2,:);
[s.price,s.life] = ld_reactor_worth(a,T,w,active,Inf);          % worth of the activity for the owner at this state
s.share = worth./s.price;
end

function [T,w,worth] = policy(a,active,Tg)
% Decisions at a given activity, with the worth that they themselves produce.
n = numel(active);  low = zeros(1,n);  high = 1e5*ones(1,n);
for i = 1:32
    worth = (low + high)/2;
    [T,w] = ld_reactor_choice(a,active,worth,ones(1,n));
    under = ld_reactor_worth(a,T,w,active,Tg) > worth;
    low(under) = worth(under);  high(~under) = worth(~under);
end
end
