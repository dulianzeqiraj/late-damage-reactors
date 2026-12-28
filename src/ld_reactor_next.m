function active = ld_reactor_next(a,ageing,w,active)
% Activity after an hour with the given rate constant of the ageing and exchange.
% Fresh catalyst has the activity 1, and the withdrawn one that of the mixture.
rate = w/a.stock + ageing;  goal = w/a.stock./rate;
active = goal + (active - goal).*exp(-a.hour*rate);
end
