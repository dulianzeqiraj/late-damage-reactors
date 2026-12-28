function E = ld_periods(D,steps)
% Damage in the period of a decision and in the periods after it, from one unit
% of load in each step of the period, divided by the number of these steps.
%   D      damage 1, 2, ... steps after a unit of load
%   steps  steps for which a decision holds
d = [0 conv(D(:)',ones(1,steps))]/steps;
d = [d zeros(1,steps*ceil(numel(d)/steps) - numel(d))];
E = sum(reshape(d,steps,[]),1);
end
