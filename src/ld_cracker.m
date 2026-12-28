function a = ld_cracker(steps,charged,turn)
% Catalytic cracking unit that adds residue to its feed. One step is an hour.
% The metals of the residue stay on the catalyst, which is renewed slowly.
% The decision is the residue fraction of the feed.
%   steps    hours for which a decision holds; decisions for a day are made at midnight
%   charged  true: the agent pays for the metals at the moment of the feed and does not see them later
%   turn     optional: cost of a change from one hour to the next, for the square of a percentage point
% The costs are rates in 1000 USD per day.
if nargin < 3, turn = 0; end
a.kind = 'cracker';  a.hold = steps;  a.charged = charged;  a.turn = turn;
a.hour = 1/24;                                     % days
a.feed = 5000;                                     % feed, t/d
a.load = a.feed/100;                               % residue for each per cent of the feed, t/d
a.stock = 250;  a.fresh = 3.5;                     % catalyst in the unit, t, and its exchange, t/d
a.T = a.stock/a.fresh;                             % mean time that metal stays on the catalyst, days
a.keep = exp(-a.hour/a.T);                         % part of the metal that is left after an hour
a.metal = 10;                                      % metal in the residue, g/t (nickel equivalents)
a.harm = 5;                                        % late damage, USD per day for each g of metal in a t of catalyst
a.gain = 40;                                       % margin of the first t of residue, USD/t
a.best = 20;                                       % residue fraction with the best margin at a mean air temperature, %
a.warm = 0.4;                                      % its decrease for each degree of the air temperature, %
a.day = 6;                                         % amplitude of the air temperature within a day, degrees
a.weather = 4;                                     % standard deviation of its other part, degrees
a.stay = exp(-1/72);                               % correlation of this part from hour to hour (three days)
a.bend = a.gain*a.load/a.best/1000;                % curvature of the margin, 1000 USD/d for the square of a percentage point
k = 1:ceil(14*a.T/a.hour);
a.D = a.harm*a.metal/a.fresh*(1 - a.keep)*a.keep.^(k-1);     % damage k hours after 1 t of residue, USD
a.P = a.harm*a.metal/a.fresh;                      % all of it, USD per t of residue: the owner does not discount these months
a.inputs = 4 - charged + (turn > 0);
a.low = 0;  a.high = 36;                           % range of the decision, %
a.levels = a.low:a.high;
a.middle = 14 - 2.5*charged;                       % about the mean cost
a.scale = a.bend*a.best^2;                         % unit of cost in the training
a.first = 20;                                      % decision of an untrained agent
end
