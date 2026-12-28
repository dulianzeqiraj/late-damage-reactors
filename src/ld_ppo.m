function [agent,info] = ld_ppo(a,o)
% Proximal policy optimization (Schulman et al., 2017) with a normal policy.
%   lambda  weight of the later steps in the advantage (Schulman et al., 2016)
%   rounds  rounds of 128 steps         sweeps  passes over the data of a round
%   noise   standard deviation of the first policy, as a part of half the range
% Other settings as in ld_dqn.
M = o.copies;  H = 128;  parts = 8;  n = M*H;  B = n/parts;  d = numel(a.first);  width = (a.high - a.low)/2;
z = ld_seed((7 + d)*M,o.seed);  order = ld_seed(n,o.seed + 1);
[actor,z] = ld_net([a.inputs 64 64 d],0.1,z);  actor.b{3}(:) = a.first;
[critic,z] = ld_net([a.inputs 64 64 1],1,z);
wide = log(o.noise*width);  m1 = 0;  m2 = 0;  done = 0;  final = actor;  m = 0;
[u,z] = ld_rand(z);
s = ld_start(a,reshape(u(1:4*M),4,M));  x = ld_see(a,s);
for t = 1:o.rounds
    f = max(0.1,1 - t/o.rounds);
    X = zeros(a.inputs,M,H);  Y = X;  V = zeros(d,M,H);  C = zeros(M,H);  P = C;  stop = false(M,H);
    for h = 1:H
        [u,z] = ld_rand(z);
        e = ld_normal([u(1:M); reshape(u(8*M+(1:(d-1)*M)),d-1,M)]);  v = ld_run(actor,x) + exp(wide).*e;
        [s,cost,q,z] = ld_hold(a,s,v,ld_normal(u(2*M+(1:M))),o.hold,z);
        if o.guard > 0, cost = cost + o.guard*sum((v - q).^2,1); end
        y = ld_see(a,s);
        X(:,:,h) = x;  Y(:,:,h) = y;  V(:,:,h) = v;  P(:,h) = sum(-e.^2/2 - wide,1);
        C(:,h) = (cost - a.middle)/a.scale;
        again = u(3*M+(1:M)) < 1/o.stay;  stop(:,h) = again;
        if any(again)
            k = find(again);
            r = ld_start(a,reshape(u(4*M+(1:4*numel(k))),4,numel(k)));
            s = ld_put(s,r,k);  y(:,k) = ld_see(a,r);
        end
        x = y;
    end
    value = reshape(ld_run(critic,reshape(X,a.inputs,n)),M,H);
    next = reshape(ld_run(critic,reshape(Y,a.inputs,n)),M,H);
    A = zeros(M,H);  g = zeros(M,1);
    for h = H:-1:1
        g = C(:,h) + o.gamma*next(:,h) - value(:,h) + o.gamma*o.lambda*g.*(1 - stop(:,h));
        A(:,h) = g;
    end
    goal = reshape(A + value,1,n);  A = reshape(A,1,n);  A = (A - mean(A))/std(A);
    X = reshape(X,a.inputs,n);  V = reshape(V,d,n);  P = reshape(P,1,n);
    for sweep = 1:o.sweeps
        [u,order] = ld_rand(order);  [~,q] = sort(u);
        for b = 1:parts
            k = q((b-1)*B+(1:B));
            [v,h1,h2] = ld_run(actor,X(:,k));
            e = (V(:,k) - v).*exp(-wide);  ratio = exp(sum(-e.^2/2 - wide,1) - P(k));
            on = ratio.*A(k) >= min(max(ratio,0.8),1.2).*A(k);        % costs: the larger of the two
            g = ratio.*A(k).*on/B;
            [dw,db] = ld_back(actor,X(:,k),h1,h2,g.*e.*exp(-wide).*width);
            actor = ld_adam(actor,dw,db,o.rate*f*max(width),0.5);
            g = sum(g.*(e.^2 - 1),2);  done = done + 1;                  % the width of the policy, with the rule of Adam
            m1 = 0.9*m1 + 0.1*g;  m2 = 0.999*m2 + 0.001*g.^2;
            wide = wide - 5*o.rate*f*sqrt(1 - 0.999^done)/(1 - 0.9^done)*m1./(sqrt(m2) + 1e-8);
            wide = max(wide,log(0.05*width));
            if t > 0.7*o.rounds, [final,m] = ld_mean(final,actor,m); end
            [v,h1,h2] = ld_run(critic,X(:,k));
            [dw,db] = ld_back(critic,X(:,k),h1,h2,(v - goal(k))/B);
            critic = ld_adam(critic,dw,db,3*o.rate*f,10);
        end
    end
end
agent = struct('type','direct','net',final,'low',a.low,'high',a.high,'view',a,'hold',o.hold);
info.updates = o.rounds;
end
