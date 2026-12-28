function v = ld_controller(a,s,N,worth)
% First move of a model predictive controller of the cracking unit. It plans the
% next N hours with the expected weather. The metal that is left on the catalyst at
% the end of the plan costs worth, in 1000 USD per g/t.
% The cost of a plan is quadratic in its N decisions. Its derivatives come from
% trial runs of the model around a constant plan.
middle = (a.low + a.high)/2;
[i,j] = find(triu(ones(N),1));  pairs = numel(i);
V = middle*ones(N,1 + 2*N + pairs);
V(:,2:N+1) = V(:,2:N+1) + eye(N);
V(:,N+2:2*N+1) = V(:,N+2:2*N+1) - eye(N);
k = 2*N + 1 + (1:pairs);
V(sub2ind(size(V),i',k)) = middle + 1;  V(sub2ind(size(V),j',k)) = middle + 1;
n = size(V,2);  J = zeros(1,n);
s.hour = s.hour*ones(1,n);  s.air = s.air*ones(1,n);  s.metal = s.metal*ones(1,n);
for t = 1:N
    [s,cost] = ld_cracker_move(a,s,V(t,:),0);
    J = J + cost/24;
end
J = J + worth*s.metal;
up = J(2:N+1)' - J(1);  down = J(N+2:2*N+1)' - J(1);
H = diag(up + down);
H(sub2ind([N N],i,j)) = J(k)' - J(1) - up(i) - up(j);
H = H + triu(H,1)';
plan = middle - H\((up - down)/2);
v = plan(1);
end
