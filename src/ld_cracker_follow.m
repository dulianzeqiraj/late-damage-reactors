function v = ld_cracker_follow(a,s,cut)
% Best residue fraction if a change from hour to hour has a cost. All costs are
% quadratic, so that the best decision is a linear function of the fraction of the hour
% before and of the best fractions expected for this and all later hours.
%   s    states of the unit
%   cut  distance from the best fraction of the hour, percentage points
b = a.bend/a.turn;  k = 1 + b/2 - sqrt(b + b^2/4);                    % part of the last decision that is kept
w = 2*pi/24;  wave = imag(exp(1i*w*(s.hour - 9))/(1 - k*exp(1i*w)));  % daily course of the coming hours
v = k*s.last + (1 - k)*(a.best - cut) - b*k*a.warm*(a.day*wave + s.air/(1 - k*a.stay));
end
