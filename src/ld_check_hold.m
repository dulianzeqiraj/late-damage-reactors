function r = ld_check_hold()
% Theorem 2, part (c): linear plants with quadratic costs, one slow state and two decisions. The
% steady state is a strict minimum. The number of Eq. (20) and the discounted plan for five discount factors.
%   between  plants with a number between 0 and 1
%   back     those that return for all factors
%   below    plants with a number between -1 and 0
%   away     those that do not return for at least one factor
%   root     largest difference between the return of the best plan and the smaller root of Eq. (22)
%   convex   smallest quotient of the two sides of Eq. (23) for random plans; it must be at least 1
%   bound    discount factor from which the example y' = y/2 + u, L = u^2/2 + u*y oscillates
z = ld_seed(1,51);  disc = [0 0.5 0.9 0.99 0.999];
r = struct('between',0,'back',0,'below',0,'away',0,'root',0,'convex',Inf,'bound',0);  more = ld_seed(1,52);
while r.between < 2000 || r.below < 2000
    v = zeros(1,9);
    for i = 1:9, [v(i),z] = ld_rand(z); end
    A = 0.999*v(1);  B = 2*v(2:3) - 1;  S = 6*v(4:5)' - 3;  Q = 6*v(6) - 3;
    R = [0.1 + 2.9*v(7), 0; 0, 0.1 + 2.9*v(8)];  R = R + 0.5*(2*v(9) - 1)*sqrt(R(1,1)*R(2,2))*[0 1; 1 0];
    x = A - B*(R\S);                                     % number of Eq. (20)
    c = (1 - A)/(B*(R\B'));  u = R\(B'*(c + B*(R\S)/(B*(R\B'))) - S);   % cheapest decision that holds y = 1
    if (Q + 2*u'*S + u'*R*u) < 1e-3 || abs(x) > 0.999, continue, end
    home = true;
    for g = disc
        [M,ok] = ld_feedback(A,B,Q,S,R,g);
        home = home && ok && abs(M) < 1;
        if x > 0 && r.between < 2000
            m = [Q - S'*(R\S) + x^2/(B*(R\B')), -x/(B*(R\B')), 1/(B*(R\B'))];   % the three constants of Eq. (21)
            w = m(3) + g*m(1);  r.root = max(r.root,abs(M + 2*m(2)/(w + sqrt(w^2 - 4*g*m(2)^2))));
            if g > 0, [q,more] = quotient(m,g,more);  r.convex = min(r.convex,q); end
        end
    end
    if x > 0
        if r.between < 2000, r.between = r.between + 1;  r.back = r.back + home; end
    elseif r.below < 2000
        r.below = r.below + 1;  r.away = r.away + ~home;
    end
end
low = 0;  high = 0.99;                                   % the example
for i = 1:40
    g = (low + high)/2;  [M,ok] = ld_feedback(0.5,1,0,1,1,g);
    if ok && abs(M) < 1, low = g; else, high = g; end
end
r.bound = low;
end

function [q,z] = quotient(m,g,z)
% Left side of Eq. (23) divided by the right side for a random difference of two plans with 30 steps.
v = zeros(1,32);
for i = 2:31, [u,z] = ld_rand(z);  v(i) = 2*u - 1; end
now = v(1:31);  next = v(2:32);  w = g.^(0:30);
left = sum(w.*(m(1)*now.^2 + 2*m(2)*now.*next + m(3)*next.^2))/2;
k = 1/sqrt(g);  chi = g*m(2)*k^2 + (m(3) + g*m(1))*k + m(2);
q = left/(chi/(2*sqrt(g))*sum(w.*now.^2));
end
