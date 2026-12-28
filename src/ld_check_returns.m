function r = ld_check_returns()
% Weights of returns that mix the critic with the costs of later steps.
% One extra unit of load is followed through a slow store, critic by critic.
%   price    largest relative difference from the formula of Table 2
%   critics  number of critics, each fitted to the returns of the one before
disc = 0.99;  lambda = 0.95;  mu = 0.998;  n = 12000;
D = (1-mu)*mu.^(0:n-1);                           % damage 1 to n steps later
s = mu.^(0:n-1);                                  % content of the store 1 to n steps later
slope = 0;  r.price = 0;
for i = 0:30
    G = 0;
    for k = n:-1:1                                % return of the step k, from the end backwards
        next = 0;
        if k < n, next = slope*s(k+1); end
        G = D(k) + disc*((1-lambda)*next + lambda*G);
    end
    price = disc*((1-lambda)*slope*s(1) + lambda*G);
    k = 1:n;
    law = sum(disc.^k.*ld_kept('returns',i,k,lambda).*D);
    r.price = max(r.price,abs(price - law)/law);
    slope = G/s(1);                               % critic fitted to the returns
end
r.critics = 31;
end
