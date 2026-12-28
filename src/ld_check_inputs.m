function r = ld_check_inputs()
% Store missing among the inputs (rows 4 and 5 of Table 2). The critic is a table
% of the fast state alone, fitted to returns of random decisions. The last five
% pairs of fast state and decision are counted as states of their own, so that
% every mean is exact.
%   price  largest error of the price on which the agent acts, for lambda 0, 0.5 and 0.95
g = [0 1; 0.3 2];  c = [0.7 -0.2; 0.1 0.4];  D = [0.5 0.1 0.4 0.3 0.2];
px = [0.4 0.6];  disc = 0.97;  m = numel(D);  n = 4^m;
pair = @(x,u) x + 2*(u - 1);                        % number of a fast state with a decision
w = [px px]/2;  loads = [g(:,1); g(:,2)]';           % chance and load of the four pairs
H = (0:n-1)';  chance = ones(n,1);  late = zeros(n,1);
for j = 1:m
    k = mod(floor(H/4^(j-1)),4) + 1;                % pair j steps ago
    chance = chance.*w(k)';  late = late + D(j)*loads(k)';
end
new = @(x,u) pair(x,u) - 1 + 4*mod(H,4^(m-1));      % history after one more step
T = sparse(2*n,2*n);  cost = zeros(2*n,1);          % states: history, then fast state
for x = 1:2
    for u = 1:2
        for y = 1:2
            T = T + sparse((x-1)*n + H + 1,(y-1)*n + new(x,u) + 1,px(y)/2,2*n,2*n);
        end
        i = (x-1)*n + (1:n);  cost(i) = cost(i) + (c(x,u) + late)/2;
    end
end
spread = kron(speye(2),ones(n,1));                  % value of the table at every state
mean_of = kron(speye(2),chance');                   % mean over the histories
lambda = [0 0.5 0.95];  r.price = zeros(1,3);
for i = 1:3
    l = lambda(i);  M = speye(2*n) - disc*l*T;
    G0 = M\cost;  G1 = M\full(disc*(1 - l)*T*spread);
    V = (eye(2) - mean_of*G1)\(mean_of*G0);         % the table is the mean of its own returns
    G = G0 + G1*V;
    for x = 1:2
        Q = zeros(1,2);
        for u = 1:2
            for y = 1:2
                next = (1 - l)*V(y) + l*G((y-1)*n + new(x,u) + 1);
                Q(u) = Q(u) + px(y)*disc*(chance'*next);
            end
        end
        k = 1:m;  law = sum(disc.^k.*ld_kept('unseen',0,k,l).*D);
        r.price(i) = max(r.price(i),abs((Q(2) - Q(1))/(g(x,2) - g(x,1)) - law));
    end
end
end
