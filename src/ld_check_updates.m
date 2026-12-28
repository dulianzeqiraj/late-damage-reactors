function r = ld_check_updates(seed)
% Theorem 1 on a small problem that is solved exactly: 6 fast states, 4
% decisions, random costs, loads and transitions, two slow stores. Value
% tables over the content of the stores are compared with the solution in
% which the load is paid at once.
%   updates  number of updates       value  largest difference of the values
%   same     true if the decisions are always equal
%   price    largest difference of the price with slow updates from Table 2
s = ld_seed(1,seed);
nx = 6;  nu = 4;  disc = 0.97;  mu = [0.90 0.995];  w = [0.3 0.05];
[p,s] = numbers(nx*nx*nu,s);  p = reshape(p,[nx nx nu]);          % p(x,next,u)
p = p./sum(p,2);
[c,s] = numbers(nx*nu,s);  c = reshape(c,nx,nu);
g = reshape(numbers(nx*nu,s),nx,nu);
top = [10 200];                                                   % largest content of the stores
[s1,s2] = ndgrid([0 top(1)],[0 top(2)]);                          % linear between the two values
V = zeros(nx,2,2);  U = zeros(nx,1);  r.value = 0;  r.price = 0;  r.same = true;
W = V;  rate = 0.05;                                              % slow updates of a second table
for n = 1:400
    Q = zeros(nx,2,2,nu);  R = Q;
    for u = 1:nu
        for x = 1:nx
            a1 = (mu(1)*s1 + g(x,u))/top(1);  a2 = (mu(2)*s2 + g(x,u))/top(2);
            d = c(x,u) + w(1)*s1 + w(2)*s2;
            Q(x,:,:,u) = d + disc*between(squeeze(sum(p(x,:,u)'.*V,1)),a1,a2);
            R(x,:,:,u) = d + disc*between(squeeze(sum(p(x,:,u)'.*W,1)),a1,a2);
        end
    end
    k = 1:n-1;  kept = sum(disc.^k'.*(mu.^(k'-1)*w'),1);         % price seen after n-1 updates
    if isempty(k), kept = 0; end
    F = zeros(nx,nu);
    for u = 1:nu, F(:,u) = c(:,u) + kept*g(:,u) + disc*p(:,:,u)*U; end
    [V,b] = min(Q,[],4);  [U,bu] = min(F,[],2);
    add = w(1)*s1*sum((disc*mu(1)).^(0:n-1)) + w(2)*s2*sum((disc*mu(2)).^(0:n-1));
    r.value = max(r.value,max(max(max(abs(V - U - reshape(add,[1 2 2]))))));
    r.same = r.same && all(all(all(b == repmat(bu,[1 2 2]))));
    slope = [W(1,2,1) - W(1,1,1), W(1,1,2) - W(1,1,1)]./top;      % worth of one unit in each store
    k = 1:2000;
    soft = sum(disc.^k.*ld_kept('soft',n-1,k,rate).*(w*(mu'.^(k-1))));
    r.price = max(r.price,abs(disc*sum(slope) - soft));
    W = (1 - rate)*W + rate*min(R,[],4);
end
r.updates = 400;
end

function v = between(t,a1,a2)
% Linear interpolation between the four corner values t.
v = (1-a1).*(1-a2)*t(1,1) + a1.*(1-a2)*t(2,1) + (1-a1).*a2*t(1,2) + a1.*a2*t(2,2);
end

function [v,s] = numbers(n,s)
% n random numbers from one stream.
v = zeros(1,n);
for i = 1:n, [v(i),s] = ld_rand(s); end
end
