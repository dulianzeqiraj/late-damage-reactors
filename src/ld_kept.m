function S = ld_kept(way,n,k,rate)
% Probability S that the link between a load and its damage k steps later is
% kept in training (Table 2).
%   'updates'  n updates of the target network
%   'soft'     n slow (soft) updates with the given rate
%   'returns'  returns that pass on the share rate (lambda), after n earlier critics
%   'unseen'   the same returns, store missing among the inputs
switch way
    case 'updates', S = double(k <= n);
    case 'soft',    S = least(n,rate,k);
    case 'returns', S = 1 - least_of(k,1 - rate,n + 1);
    case 'unseen',  S = rate.^k;
end
end

function p = least(n,r,k)
% Probability of at least k successes in n trials, for a row k.
j = 0:max(k);
t = zeros(size(j));
in = j <= n;
t(in) = exp(gammaln(n+1) - gammaln(j(in)+1) - gammaln(n-j(in)+1) + j(in)*log(r) + (n-j(in))*log(1-r));
c = 1 - [0 cumsum(t)];                              % c(i) at least i-1 successes
p = max(c(k+1),0);
end

function p = least_of(n,r,k)
% Probability of at least k successes in n trials, for a row n and one k.
p = zeros(size(n));
if r <= 0, return, end
if r >= 1, p = double(n >= k); return, end
t = zeros(size(n));                                 % probability of fewer than k successes
for j = 0:k-1
    in = n >= j;
    t(in) = t(in) + exp(gammaln(n(in)+1) - gammaln(j+1) - gammaln(n(in)-j+1) + j*log(r) + (n(in)-j)*log(1-r));
end
p = max(1 - t,0);
end
