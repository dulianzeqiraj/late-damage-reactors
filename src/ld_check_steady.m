function r = ld_check_steady()
% Theorem 2 on random plants with three slow states and two decisions. The change of the
% states and the cost are smooth and not linear.
%   price     slope of the discounted cost with respect to one decision against the price of
%             part (a), five discount factors, largest relative difference
%   charged   the same slope with the charge, divided by the slope without it, largest value
%   steady    difference between the decisions that hold a plant with the charge and the
%             best steady state
%   rate      rate of the return of a one-step controller to this state against part (b)
%   returns   number of plants to which it returns
%   named     number of plants for which part (b) says so
%   agree     number of plants in which both answers are the same
%   every     number of the named plants to which agents with all five discount factors return, from
%             the first and second derivatives at the steady state
z = ld_seed(1,31);  disc = [0 0.5 0.9 0.99 0.999];
r = struct('price',0,'charged',0,'steady',0,'rate',0,'returns',0,'named',0,'agree',0,'every',0,'plants',0);
while r.plants < 40
    v = zeros(1,60);
    for i = 1:60, [v(i),z] = ld_rand(z); end
    a = plant(v);
    [y,u,p,ok] = best(a);
    if ~ok, continue, end
    r.plants = r.plants + 1;
    [fy,fu,cy,cu] = slopes(a,y,u);
    for g = disc
        q = (eye(3) - g*fy')\cy;                        % worth of the states for the agent
        law = cu + g*fu'*q;
        [plain,paid] = change(a,y,u,p,g);
        r.price = max(r.price,norm(plain - law)/max(norm(cu),1e-3));
        r.charged = max(r.charged,norm(paid)/max(norm(cu),1e-3));
    end
    w = now(a,y,u,p);  r.steady = max(r.steady,norm(w - u));
    M = zeros(3);  h = 1e-4;                             % one step of the controlled plant
    for i = 1:3
        e = zeros(3,1);  e(i) = h;
        M(:,i) = (step(a,y + e,now(a,y + e,u,p)) - step(a,y - e,now(a,y - e,u,p)))/(2*h);
    end
    [~,Luu,Luy] = curve(a,y,u,p);
    law = fy - fu*(Luu\Luy);
    r.rate = max(r.rate,max(max(abs(M - law))));
    named = max(abs(eig(law))) < 1;
    Lyy = zeros(3);  k = [y; u; p];                      % curvature with respect to the states
    for i = 1:3
        e = zeros(8,1);  e(i) = h;  d = conditions(a,k + e) - conditions(a,k - e);  Lyy(:,i) = d(6:8)/(2*h);
    end
    every = named;
    for g = disc
        [M,ok] = ld_feedback(fy,fu,(Lyy + Lyy')/2,Luy,Luu,g);  every = every && ok && max(abs(eig(M))) < 1;
    end
    x = y + 0.01*[1; -1; 1];
    for k = 1:20000
        x = step(a,x,now(a,x,u,p));
        if norm(x - y) < 1e-7 || norm(x) > 1e3, break, end
    end
    back = norm(x - y) < 1e-6;
    r.returns = r.returns + back;  r.named = r.named + named;  r.agree = r.agree + (back == named);  r.every = r.every + every;
end
end

function a = plant(v)
a.D = 0.02 + 0.2*v(1:3)';                                % part of each state that is lost in a step
a.C = 0.1*reshape(2*v(4:9) - 1,3,2);  a.G = 0.05*reshape(2*v(10:18) - 1,3,3);  a.H = 0.1*reshape(2*v(19:24) - 1,3,2);
a.c = 0.6*v(25:27)' - 0.1;  a.R = 2*v(28:30)';  a.S = 1.5*reshape(2*v(31:36) - 1,3,2);
a.o = 2*v(37:38)' - 1;  a.Q = 0.5 + v(39:40)';  a.y = v(41:43)';
end

function x = step(a,y,u)
x = y - a.D.*(y - a.y) + a.C*u + a.G*tanh(y) + (a.H*u).*y;
end

function l = cost(a,y,u)
l = sum(a.Q.*(u - a.o).^2)/2 + sum(a.Q.*(u - a.o).^4)/20 + a.c'*y + sum(a.R.*y.^2)/2 + y'*a.S*u;
end

function [fy,fu,cy,cu] = slopes(a,y,u)
h = 1e-5;  fy = zeros(3);  fu = zeros(3,2);  cy = zeros(3,1);  cu = zeros(2,1);
for i = 1:3
    e = zeros(3,1);  e(i) = h;
    fy(:,i) = (step(a,y + e,u) - step(a,y - e,u))/(2*h);  cy(i) = (cost(a,y + e,u) - cost(a,y - e,u))/(2*h);
end
for i = 1:2
    e = zeros(2,1);  e(i) = h;
    fu(:,i) = (step(a,y,u + e) - step(a,y,u - e))/(2*h);  cu(i) = (cost(a,y,u + e) - cost(a,y,u - e))/(2*h);
end
end

function [g,Luu,Luy] = curve(a,y,u,p)
% Slope and curvature of cost + charge with respect to the decision.
h = 1e-4;  g = zeros(2,1);  Luu = zeros(2);  Luy = zeros(2,3);
one = @(y,u) slope_u(a,y,u,p);
g = one(y,u) + 0*g;
for i = 1:2, e = zeros(2,1);  e(i) = h;  Luu(:,i) = (one(y,u + e) - one(y,u - e))/(2*h); end
for i = 1:3, e = zeros(3,1);  e(i) = h;  Luy(:,i) = (one(y + e,u) - one(y - e,u))/(2*h); end
end

function g = slope_u(a,y,u,p)
g = a.Q.*(u - a.o) + a.Q.*(u - a.o).^3/5 + a.S'*y + a.C'*p + a.H'*(p.*y);
end

function u = now(a,y,u,p)
% Decision of a controller that sees one step only and pays the charge.
for k = 1:30
    g = slope_u(a,y,u,p);
    if norm(g) < 1e-13, break, end
    u = u - diag(a.Q + 0.6*a.Q.*(u - a.o).^2)\g;
end
end

function [y,u,p,ok] = best(a)
% Best steady state and its multiplier, by Newton steps on the steady-state conditions.
y = a.y;  u = a.o;  p = zeros(3,1);  x = [y; u; p];  ok = false;
for k = 1:60
    F = conditions(a,x);  J = zeros(8);
    for i = 1:8, e = zeros(8,1);  e(i) = 1e-6;  J(:,i) = (conditions(a,x + e) - conditions(a,x - e))/2e-6; end
    d = J\F;  x = x - d*min(1,0.5/norm(d));
    if norm(F) < 1e-10, ok = true;  break, end
end
y = x(1:3);  u = x(4:5);  p = x(6:8);
if ok
    [fy,fu] = slopes(a,y,u);
    dy = (eye(3) - fy)\fu;  H = zeros(2);  h = 1e-3;       % smallest cost among the steady states nearby
    for i = 1:2
        for j = 1:2
            for s = [1 -1]
                for t = [1 -1]
                    e = zeros(2,1);  e(i) = e(i) + s*h;  e(j) = e(j) + t*h;  w = y + dy*e;
                    for n = 1:20, [gy,~] = slopes(a,w,u + e);  w = w + (eye(3) - gy)\(step(a,w,u + e) - w); end
                    H(i,j) = H(i,j) + s*t*cost(a,w,u + e)/(4*h^2);
                end
            end
        end
    end
    ok = min(eig((H + H')/2)) > 0.05 && max(abs(eig(fy))) < 1 && norm(y) < 5;
end
end

function F = conditions(a,x)
y = x(1:3);  u = x(4:5);  p = x(6:8);
fy = diag(1 - a.D + a.H*u) + a.G*diag(1 - tanh(y).^2);
cy = a.c + a.R.*y + a.S*u;
F = [step(a,y,u) - y; slope_u(a,y,u,p); cy + fy'*p - p];
end

function [plain,paid] = change(a,y,u,p,g)
% Slope of the discounted cost with respect to the decision of the first step. The later
% decisions stay at their steady values.
h = 1e-4;  plain = zeros(2,1);  paid = plain;  n = 1;
if g > 0, n = min(20000,ceil(log(1e-12)/log(g))); end
for i = 1:2
    for s = [1 -1]
        e = zeros(2,1);  e(i) = s*h;  x = y;  w = 1;
        for k = 1:n
            v = u + e*(k == 1);  l = cost(a,x,v) - cost(a,y,u);  new = step(a,x,v);
            plain(i) = plain(i) + s*w*l/(2*h);
            paid(i) = paid(i) + s*w*(l + p'*(new - x))/(2*h);
            x = new;  w = w*g;
            if k > 5 && norm(x - y) < 1e-13, break, end
        end
    end
end
end
