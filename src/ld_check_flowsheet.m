function r = ld_check_flowsheet()
% Shares of units that are joined to a plant, against the sum over the damage that
% leaves the plant step by step after one unit of load.
%   series    two units one after the other: the shares are multiplied
%   parallel  two units side by side: mean of the shares, weighted with the damage
%   loop      the part p of the flow leaves a loop at the end of each pass
%   gain      damage of the loop in all, against 1/p
%   mixed     the loop with one well-mixed store, against a store with p times its exchange
disc = 0.99;  n = 8000;  k = 1:n;  w = disc.^k;
r = struct('series',0,'parallel',0,'loop',0,'gain',0,'mixed',0);
for T = [5 40]
    a = zeros(1,n);  a(1:2000) = ld_damage(exp(-1/T),1,2000);     % well-mixed store
    b = zeros(1,n);  b(1:2000) = ld_damage(exp(-1/(3*T)),3,2000);  % three stores
    a = a/sum(a);  b = b/sum(b);  A = sum(w.*a);  B = sum(w.*b);  % shares of the units
    y = zeros(1,n);  y(1:4000) = [0 conv(a(1:2000),b(1:2000))];    % the first unit feeds the second
    r.series = max(r.series,abs(sum(w.*y)/sum(y)/(A*B) - 1));
    y = 0.3*a + 0.7*b;
    r.parallel = max(r.parallel,abs(sum(w.*y)/sum(y)/(0.3*A + 0.7*B) - 1));
    for p = [0.02 0.1 0.5]
        y = loop(b,p);
        r.loop = max(r.loop,abs(p*sum(w.*y)/(p*B/(1 - (1 - p)*B)) - 1));
        if T == 5 && p == 0.5, r.gain = abs(p*sum(y) - 1); end
        y = loop(a,p);  c = 1 - p*(1 - exp(-1/T));
        r.mixed = max(r.mixed,abs(p*sum(w.*y)/sum(w.*(1 - c).*c.^(k-1)) - 1));
    end
end
end

function y = loop(a,p)
% Outflow at the end of the pass, step by step. One unit enters in step 0.
n = numel(a);  m = 2000;  y = zeros(1,n);  x = zeros(1,n);  x(1) = 1;
back = a(m:-1:1);
for t = 1:n
    j = max(1,t - m + 1):t;                                      % what has entered in the last m steps
    y(t) = sum(back(m - numel(j) + 1:m).*x(j));
    if t < n, x(t + 1) = (1 - p)*y(t); end
end
end
