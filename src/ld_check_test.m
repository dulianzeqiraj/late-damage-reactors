function r = ld_check_test()
% Length of a test, step by step: the store is run with the constant decision of an
% agent that counts the whole damage and with that of an agent that counts a part
% of it. Cost of a cut v in the load: v^2/2.
%   steps  largest difference between the step in which the ranking changes and Eq. (28)
%   turns  largest number of changes of the ranking in 20000 steps
%   safe   true if every change comes before the length 2 theta/(1 - share)
r.steps = 0;  r.turns = 0;  r.safe = true;  n = 20000;  P = 0.4;
D{1} = ld_damage(exp(-1/150),1,n);                  % one store
D{2} = ld_damage(exp(-1/60),3,n);                   % three stores
D{3} = double(1:n == 200);                          % all damage after 200 steps
for i = 1:3
    F = [0 cumsum(D{i}(1:n-1))];                    % part of the damage that has arrived after 0, 1, ... steps
    middle = sum((1:n).*D{i});                      % mean arrival time
    for share = [0 0.25 0.5 0.75]
        total = zeros(2,n);  v = P*[1 share];
        for j = 1:2, total(j,:) = cumsum(v(j)^2/2 + P*(1 - v(j))*F); end
        cheap = total(2,:) < total(1,:) - 1e-9;     % the short-sighted agent looks cheaper
        law = cumsum(F)./(1:n) < (1 + share)/2 - 1e-9;
        r.steps = max(r.steps,abs(sum(cheap) - sum(law)));
        r.turns = max(r.turns,sum(diff(cheap) ~= 0));
        r.safe = r.safe && find(cheap,1,'last') <= 2*middle/(1 - share);
    end
end
end
