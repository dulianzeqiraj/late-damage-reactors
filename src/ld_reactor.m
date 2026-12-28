function a = ld_reactor(steps,price,change)
% Well-mixed reactor with a catalyst that ages and is exchanged during operation.
% The feed A gives the product B on the catalyst and the by-product C without it. Decisions
% are the temperature and the amount of fresh catalyst. One step is an hour.
%   steps   hours for which a decision holds
%   price   worth of the activity (1000 USD for the whole stock), 0: agent without the charge
%   change  optional: structure with other values of the fields below
% The costs are rates in 1000 USD per day.
a.kind = 'reactor';  a.hold = steps;  a.price = price;
a.hour = 1/24;                                     % days
a.feed = 1000;                                     % feed, t/d
a.spread = 0.1;                                    % standard deviation of the feed, part of its mean
a.stay = exp(-1/24);                               % correlation of the feed from hour to hour (one day)
a.stock = 100;                                     % catalyst in the reactor, t
a.fresh = [4; 1];                                  % price of the first t/d of fresh catalyst and its rise for each t/d, 1000 USD/t
a.gain = 0.1;                                      % margin of the product, 1000 USD/t
a.loss = 0.1;                                      % loss through the by-product, 1000 USD/t
a.middle_T = 500;                                  % temperature of the following constants, deg C
a.fast = 3;                                        % rate constant of A -> B with fresh catalyst times the space time
a.side = 0.1;                                      % rate constant of A -> C times the space time
a.decay = 0.01;                                    % rate constant of the ageing, 1/d
a.energy = [90; 200; 150];                         % activation energies of the three steps, kJ/mol
a.range_T = [460 540];                             % limits of the temperature, deg C
a.range_w = [0.2 3];                               % limits of the exchange, t/d; the lower one replaces lost fines
if nargin > 2, a = ld_set(a,change); end
a.inputs = 2;
a.low = [-1; -1];  a.high = [1; 1];                % decisions of the agent, scaled to the two ranges
[x,y] = meshgrid(linspace(-1,1,17),linspace(-1,1,8));
a.levels = [x(:)'; y(:)'];
a.middle = -40;                                    % about the mean cost
a.scale = 20;                                      % unit of cost in the training
a.first = [0; 0];                                  % decision of an untrained agent
end
