function [rule,r] = ld_reactor_best(a,discount)
% Best rule of the reactor for a given discount factor of an hour, by policy iteration on
% a grid of feeds and activities. A factor of 1 stands for the best mean profit.
%   rule  structure for ld_rule    r  long-run means of this rule on the grid
feeds = 7;  A = linspace(0.05,1,191);  n = feeds*numel(A);  m = numel(A);
p = (1 + a.stay)/2;  P = [p 1-p; 1-p p];           % chain with the mean, spread and correlation of the feed
for k = 3:feeds
    B = zeros(k);  i = 1:k-1;  j = 2:k;
    B(i,i) = B(i,i) + p*P;  B(i,j) = B(i,j) + (1-p)*P;
    B(j,i) = B(j,i) + (1-p)*P;  B(j,j) = B(j,j) + p*P;
    B(2:k-1,:) = B(2:k-1,:)/2;  P = B;
end
z = linspace(-1,1,feeds)*sqrt(feeds - 1);
[x,y] = meshgrid(linspace(a.range_T(1),a.range_T(2),81),linspace(a.range_w(1),a.range_w(2),29));
T = x(:)';  w = y(:)';  d = numel(T);  one = ones(1,d);
next = zeros(m,d);  cost = zeros(m,d,feeds);
for i = 1:m
    [~,ageing] = ld_reactor_rates(a,T,w,A(i),1);
    next(i,:) = min(max(ld_reactor_next(a,ageing,w,A(i)),A(1)),A(end));
    for k = 1:feeds
        cost(i,:,k) = a.price*(A(i) - next(i,:))/a.hour - ld_reactor_rates(a,T,w,A(i)*one,1 + a.spread*z(k));
    end
end
place = min(floor((next - A(1))/(A(2) - A(1))) + 1,m - 1);  part = (next - A(place))/(A(2) - A(1));
best = ceil(d/2)*ones(m,feeds);  row = (1:m)';
for turn = 1:100
    M = sparse(n,n);  c = zeros(n,1);
    for k = 1:feeds
        i = sub2ind([m d],row,best(:,k));  c((k-1)*m+row) = cost(i + (k-1)*m*d);
        S = sparse([row; row],[place(i); place(i) + 1],[1 - part(i); part(i)],m,m);
        for j = 1:feeds, M((k-1)*m+row,(j-1)*m+row) = P(k,j)*S; end
    end
    if discount < 1
        V = (speye(n) - discount*M)\c;
    else                                           % mean cost per hour and relative values
        V = [speye(n) - M, ones(n,1); sparse(1,ceil(n/2),1,1,n + 1)]\[c; 0];  V = V(1:n);
    end
    V = reshape(V,m,feeds)*P';  old = best;
    for k = 1:feeds
        W = V(:,k);  Q = cost(:,:,k) + discount*((1 - part).*W(place) + part.*W(place + 1));
        [q,j] = min(Q,[],2);  i = sub2ind([m d],row,best(:,k));
        better = q < Q(i) - 1e-9;  best(better,k) = j(better);
    end
    if isequal(old,best), break, end
end
rule = struct('type','table','feed',z,'active',A,'T',T(best),'w',w(best),'hold',1);
x = [M' - speye(n); ones(1,n)]\[zeros(n,1); 1];    % long-run distribution
r.T = x'*rule.T(:);  r.w = x'*rule.w(:);  r.active = x'*repmat(A',feeds,1);
r.profit = 0;
for k = 1:feeds
    i = (k-1)*m + row;
    r.profit = r.profit + x(i)'*ld_reactor_rates(a,rule.T(:,k)',rule.w(:,k)',A,1 + a.spread*z(k))';
end
r.turns = turn;
end
