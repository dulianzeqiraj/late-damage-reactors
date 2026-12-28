function r = ld_check_shares()
% Closed forms of the share (Table 1) against sums over the arrival times and against
% steady balances of a reactant with the rate constant 1/Tg.
%   stores, dispersion, run  largest relative difference
%   network   vessels with bypass, recycle and dead zones: share from the tracer curve at the
%             outlet against the unconverted part of the reactant, largest difference
%   content   damage by the content of these vessels and of tanks in series, against the
%             conversion divided by the ratio of the times, largest difference
Tg = 1.9;  theta = [0.2 1 5 20];  r.stores = 0;  r.dispersion = 0;  r.run = 0;  r.network = 0;  r.content = 0;
for i = 1:numel(theta)
    a = theta(i);
    x = linspace(log(1e-7*a),log(400*a),400001);  t = exp(x);  dx = x(2) - x(1);
    for m = [1 3 10]
        f = (m/a)^m*t.^(m-1).*exp(-m*t/a)/gamma(m);
        r.stores = max(r.stores,abs(sum(f.*exp(-t/Tg).*t)*dx/ld_share('stores',a,Tg,m) - 1));
        inside = 1 - gammainc(m*t/a,m);
        r.content = max(r.content,abs(sum(inside.*exp(-t/Tg).*t)*dx/a - (1 - ld_share('stores',a,Tg,m))/(a/Tg)));
    end
    for P = [0.5 5 30]
        c = [vessel(P,a/Tg,1000) vessel(P,a/Tg,2000)];           % the error falls with the square of the cell length
        r.dispersion = max(r.dispersion,abs((4*c(2) - c(1))/3/ld_share('dispersion',a,Tg,P) - 1));
    end
    x = ((1:200000) - 0.5)*a/200000;                      % damage spread evenly over the time a
    r.run = max(r.run,abs(mean(exp(-x/Tg))/ld_share('run',a,Tg) - 1));
end
z = ld_seed(1,21);
for i = 1:20
    [A,b,c,z] = network(5,z);  n = 5;                     % dy/dt = A*y + b*inlet, outlet c*y, amounts y
    h = 0.02;  S = expm(h*A);  y = b;  sum_now = 0;  sum_all = 0;  in_now = 0;  in_all = 0;
    for k = 0:20000                                       % pulse at the inlet, Simpson's rule in time
        w = h/3*(2 + 2*mod(k,2) - (k == 0) - (k == 20000));
        sum_now = sum_now + w*exp(-k*h/Tg)*(c*y);  sum_all = sum_all + w*(c*y);
        in_now = in_now + w*exp(-k*h/Tg)*sum(y);  in_all = in_all + w*sum(y);  y = S*y;
    end
    left = c*((eye(n)/Tg - A)\b);
    r.network = max(r.network,abs(sum_now/sum_all - left));
    r.content = max(r.content,abs(in_now/in_all - (1 - left)/(in_all/Tg)));      % in_all is the mean residence time
end
end

function c = vessel(P,Da,n)
% Reactant that leaves a closed vessel with dispersion, n cells, Peclet number P.
d = n/P;  e = ones(n,1);  up = d - 0.5;  down = d + 0.5;       % exchange between two cells
A = spdiags([-down*e (up + down + Da/n)*e -up*e],-1:1,n,n);
A(1,1) = down + Da/n;  A(n,n) = up + 1 + Da/n;
x = A\[1; zeros(n-1,1)];
c = x(n) + (x(n) - x(n-1))/2;  c = (c + x(n))/2;               % between the last cell and the wall
end

function [A,b,c,z] = network(n,z)
% Vessels with random volumes that exchange random flows. A part of the feed goes to each
% vessel, and a part of each vessel's flow leaves the plant.
v = zeros(1,n*n + 3*n);
for i = 1:numel(v), [v(i),z] = ld_rand(z); end
F = reshape(v(1:n*n),n,n).^3;  F(1:n+1:end) = 0;           % flow from vessel j to vessel i
in = v(n*n+(1:n))'.^2;  in = in/sum(in);  V = 0.2 + 2*v(n*n+n+(1:n))';  part = 0.1 + v(n*n+2*n+(1:n))';
x = (diag(part) + eye(n) - F./max(sum(F,1),1e-12))\in;     % flow through each vessel, 1 + part leaves it
F = F./max(sum(F,1),1e-12).*x';  out = part.*x;
A = (F - diag(x + out))./V';  b = in;  c = (out./V)';
end
