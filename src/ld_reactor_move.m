function [s,cost,v,late] = ld_reactor_move(a,s,v,z)
% One hour of the reactor with the scaled decisions v. The normal numbers z change the feed.
% With the charge, the agent pays for the activity that is lost in this hour.
v = min(max(v,a.low),a.high);
[T,w] = ld_reactor_scale(a,v);
[profit,ageing] = ld_reactor_rates(a,T,w,s.active,1 + a.spread*s.feed);
active = ld_reactor_next(a,ageing,w,s.active);
late = a.price*(s.active - active)/a.hour;
cost = late - profit;
s.active = active;
s.feed = max(min(a.stay*s.feed + sqrt(1 - a.stay^2)*z,4),-4);
end
