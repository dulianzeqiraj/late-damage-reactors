function s = ld_start(a,u)
% States of the model at the start, one for each column of the uniform
% random numbers u (4 x n).
switch a.kind
    case 'cracker', s = ld_cracker_start(a,u);
    case 'reactor', s = ld_reactor_start(u);
    otherwise
        s.hour = floor(24*u(1,:));
        s.e = 0.084*ld_normal(u(2,:));              % departure of the wish from its daily course
        s.store = repmat(0.5 + 0.6*u(3,:),a.stores,1);
end
end
