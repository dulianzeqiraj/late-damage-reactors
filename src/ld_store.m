function a = ld_store(T,stores,seen)
% One slow store, or several equal ones in series. One step is an hour, and a load of
% about 1 is wanted in every hour.
%   T       mean time until the damage of a load arrives, days
%   stores  number of the stores in series, which share this time
%   seen    true if the content of the stores is an input of the agent
a.kind = 'store';  a.hour = 1/24;                  % days
a.keep = exp(-a.hour/(T/stores));                  % part of a store that is left after an hour
a.stores = stores;  a.seen = seen;
a.P = 0.4;                                         % late damage of one unit of load
a.D = a.P*ld_damage(a.keep,stores,ceil(25*T/a.hour) + 500);   % the same, k hours after the load
a.inputs = 3 + stores*seen;
a.low = -0.2;  a.high = 0.7;                       % cut of the load: range of the decision
a.levels = a.low:0.05:a.high;
a.middle = 0.8*a.P + 0.05;  a.scale = 1;           % about the mean cost of an hour, unit of cost
a.first = 0.2;                                     % decision of an untrained agent
end
