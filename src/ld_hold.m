function [s,cost,q,z] = ld_hold(a,s,v,e,steps,z)
% The steps for which one decision v holds. The first step uses the normal
% numbers e, every further step draws its own numbers from the stream z.
%   cost, q  mean cost and mean load of these steps
[s,cost,q] = ld_move(a,s,v,e);
for i = 2:steps
    [u,z] = ld_rand(z);
    [s,c,p] = ld_move(a,s,v,ld_normal(u(1:size(v,2))));
    cost = cost + c;  q = q + p;
end
cost = cost/steps;  q = q/steps;
end
