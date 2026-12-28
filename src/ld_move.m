function [s,cost,q,late] = ld_move(a,s,v,z)
% One step: decision v, normal random numbers z for the wish, the weather or the feed.
%   cost  cost of the step       late  part of the cost caused by earlier loads
%   q     load of the step, or the decision within its limits
switch a.kind
    case 'cracker', [s,cost,q,late] = ld_cracker_move(a,s,v,z);
    case 'reactor', [s,cost,q,late] = ld_reactor_move(a,s,v,z);
    otherwise
        d = max(1 + 0.35*sin(2*pi*(s.hour - 7)/24) + s.e,0);
        v = min(v,d);  q = d - v;                   % v is the cut of the load
        late = a.P*s.store(end,:);
        cost = v.^2/2 + late;
        in = q;
        for i = 1:a.stores
            s.store(i,:) = a.keep*s.store(i,:) + (1 - a.keep)*in;  in = s.store(i,:);
        end
        s.e = 0.7*s.e + 0.06*z;
        s.hour = s.hour + 1;
end
end
