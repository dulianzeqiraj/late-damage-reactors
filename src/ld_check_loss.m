function r = ld_check_loss(seed)
% Extra cost of a wrong price on small random problems: from the areas
% under the curve of the load, against the cost of the decisions themselves.
%   loss  largest difference of the two, divided by the loss without any charge
%   rise  largest increase of the load with the price; it must not be positive
disc = 0.98;  nx = 5;  nu = 8;  r.loss = 0;  r.rise = 0;
s = ld_seed(1,seed);
for trial = 1:20
    v = zeros(1,nx*nx*nu + 2*nx*nu + nx);
    for i = 1:numel(v), [v(i),s] = ld_rand(s); end
    p = reshape(v(1:nx*nx*nu),[nx nx nu]);  p = p./sum(p,2);  v(1:nx*nx*nu) = [];
    c = reshape(v(1:nx*nu),nx,nu);  g = reshape(v(nx*nu+(1:nx*nu)),nx,nu);
    from = v(2*nx*nu+(1:nx));  from = from/sum(from);
    P = 1.2;  q = linspace(0,P,4001);  C = zeros(size(q));  G = C;  b = [];
    for i = 1:numel(q)
        [b,Cx,Gx] = solve(c,g,p,disc,q(i),b);
        C(i) = from*Cx;  G(i) = from*Gx;
    end
    J = C + P*G;  i = 1 + round(0.3*4000);
    direct = J(i) - J(end);
    areas = sum((G(i) - (G(i:end-1) + G(i+1:end))/2).*diff(q(i:end)));
    r.loss = max(r.loss,abs(direct - areas)/max(J(1) - J(end),1e-12));
    r.rise = max(r.rise,max(diff(G)));
end
r.trials = 20;
end

function [b,C,G] = solve(c,g,p,disc,q,b)
% best decisions for the price q by policy iteration, their cost and load
[nx,nu] = size(c);
if isempty(b), b = ones(nx,1); end
for it = 1:100
    A = zeros(nx);  k = sub2ind([nx nu],(1:nx)',b);
    for x = 1:nx, A(x,:) = p(x,:,b(x)); end
    M = eye(nx) - disc*A;
    V = M\(c(k) + q*g(k));  F = zeros(nx,nu);
    for u = 1:nu, F(:,u) = c(:,u) + q*g(:,u) + disc*p(:,:,u)*V; end
    [m,new] = min(F,[],2);
    new(F(k) <= m + 1e-12) = b(F(k) <= m + 1e-12);
    if all(new == b), break, end
    b = new;
end
C = M\c(k);  G = M\g(k);
end
