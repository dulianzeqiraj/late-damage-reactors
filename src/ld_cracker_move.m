function [s,cost,v,late] = ld_cracker_move(a,s,v,z)
% One hour of the cracking unit with v per cent of residue in the feed, between the
% limits a.low and a.high. The normal numbers z change the weather.
v = min(max(v,a.low),a.high);
late = a.harm*s.metal/1000;
cost = a.bend/2*(ld_cracker_best(a,s) - v).^2;      % margin lost against the best fraction of the hour
if a.turn > 0, cost = cost + a.turn/2*(v - s.last).^2;  s.last = v; end
if a.charged
    cost = cost + a.P*a.load/1000*v;
else
    cost = cost + late;
end
s.metal = a.keep*s.metal + (1 - a.keep)*a.load*a.metal/a.fresh*v;
s.air = a.stay*s.air + a.weather*sqrt(1 - a.stay^2)*z;
s.hour = s.hour + 1;
end
