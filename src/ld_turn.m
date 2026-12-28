function t = ld_turn(F,time,share)
% Length of a test after which the far-sighted agent has the lower mean cost.
%   F      part of the damage that has arrived at the given times
%   share  part of the damage that the other agent counts
m = cumsum((F(1:end-1) + F(2:end))/2.*diff(time))./time(2:end);
i = find(m >= (1 + share)/2,1);
if isempty(i), t = NaN; else, t = time(i+1); end
end
