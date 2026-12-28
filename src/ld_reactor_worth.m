function [worth,life] = ld_reactor_worth(a,T,w,active,Tg)
% Worth of the activity at a steady state, 1000 USD for the whole stock: its daily profit
% times the time for which it counts.
%   life  mean time for which a unit of activity stays in the reactor, days
%   Tg    look-ahead time of the agent, days; Inf for the owner of the plant
h = 1e-5;
[up,ageing] = ld_reactor_rates(a,T,w,active + h,1);
slope = (up - ld_reactor_rates(a,T,w,active - h,1))/(2*h);
life = 1./(w./a.stock + ageing);
worth = slope./(1./life + 1./Tg);
end
