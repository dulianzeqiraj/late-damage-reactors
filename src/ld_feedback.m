function [M,ok] = ld_feedback(A,B,Q,S,R,g)
% Best rule of a discounted plan near a steady state at which the slopes of the cost are zero.
% The deviations follow y' = A*y + B*u, and a step costs y'*Q*y/2 + u'*S*y + u'*R*u/2.
%   g   discount factor
%   M   matrix by which the deviation is multiplied in each step under this rule
%   ok  false if no best rule was found
P = zeros(size(A));  ok = false;  M = A;
for k = 1:200000
    H = R + g*B'*P*B;  H = (H + H')/2;
    if min(eig(H)) <= 1e-10, return, end
    K = H\(S + g*B'*P*A);
    new = Q + g*A'*P*A - (S + g*B'*P*A)'*K;  new = (new + new')/2;
    change = max(max(abs(new - P)));  P = new;
    if change < 1e-12*(1 + max(max(abs(P)))), ok = true;  break, end
    if ~(max(max(abs(P))) < 1e9), return, end
end
M = A - B*((R + g*B'*P*B)\(S + g*B'*P*A));
end
