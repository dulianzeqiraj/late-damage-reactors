function s = ld_cracker_start(a,u)
% States of the cracking unit at the start, one for each column of the
% uniform random numbers u (4 x n).
s.hour = a.hold*floor(24/a.hold*u(1,:));
s.air = a.weather*ld_normal(u(2,:));                % departure of the air temperature from its daily course
s.metal = 1400 + 1800*u(3,:);                       % metal on the catalyst, g/t
s.last = 5 + 20*u(4,:);                             % residue fraction in the hour before, %
end
