function [agent,info] = ld_dqn(a,o)
% Deep Q-network (Mnih et al., 2015) in the double form (van Hasselt et al., 2016).
%   a  model (store, cracking unit or reactor),   o  settings:
%   gamma    discount factor            length  simulated steps of each copy of the model
%   copies   copies side by side        steps   gradient steps per simulated step
%   every    gradient steps between two updates of the target network
%   stay     steps after which a copy starts again from a new state, on average
%   rate     learning rate              seed    number that starts the random numbers
%   limit    largest slope of the loss  hold    steps for which a decision holds; the training then
%            counts length and steps in decisions
%   mean     true: no discount; the mean cost of a step is learned and subtracted from every target
%            (Wan et al., 2021)
% The agent keeps the mean weights of the last 30 per cent of the training.
M = o.copies;  B = 256;  L = size(a.levels,2);  room = 2e5;
z = ld_seed(8*M + max(2,o.steps)*B,o.seed);
[net,z] = ld_net([a.inputs 64 64 L],0.1,z);  slow = net;
bx = zeros(a.inputs,room);  by = bx;  bv = zeros(1,room);  bc = bv;
have = 0;  at = 0;  done = 0;  final = net;  m = 0;  level = 0;
[u,z] = ld_rand(z);
s = ld_start(a,reshape(u(1:4*M),4,M));  x = ld_see(a,s);
for t = 1:o.length
    [u,z] = ld_rand(z);
    chance = max(0.05,1 - t/(0.25*o.length));
    [~,i] = min(ld_run(net,x),[],1);
    k = u(1:M) < chance;  i(k) = ceil(u(M+find(k))*L);
    [s,cost,~,z] = ld_hold(a,s,a.levels(:,i),ld_normal(u(2*M+(1:M))),o.hold,z);
    y = ld_see(a,s);  again = u(3*M+(1:M)) < 1/o.stay;
    k = mod(at + (0:M-1),room) + 1;  at = k(end);  have = min(room,have + M);
    bx(:,k) = x;  by(:,k) = y;  bv(k) = i;  bc(k) = (cost - a.middle)/a.scale;
    if any(again)
        k = find(again);
        r = ld_start(a,reshape(u(4*M+(1:4*numel(k))),4,numel(k)));
        s = ld_put(s,r,k);  y(:,k) = ld_see(a,r);
    end
    x = y;
    if have < 20*B, continue, end
    rate = o.rate*(1 - 0.9*(t > 0.7*o.length));
    for step = 1:o.steps
        k = ceil(u(8*M+(step-1)*B+(1:B))*have);
        [~,i] = min(ld_run(net,by(:,k)),[],1);
        next = ld_run(slow,by(:,k));
        goal = bc(k) + o.gamma*next(i + (0:B-1)*L) - level;
        [q,h1,h2] = ld_run(net,bx(:,k));
        i = bv(k) + (0:B-1)*L;
        if o.mean, level = level + rate*mean(goal - q(i)); end
        g = zeros(L,B);  g(i) = max(min(q(i) - goal,o.limit),-o.limit)/B;
        [dw,db] = ld_back(net,bx(:,k),h1,h2,g);
        net = ld_adam(net,dw,db,rate,10);
        if t > 0.7*o.length, [final,m] = ld_mean(final,net,m); end
        done = done + 1;
        if mod(done,o.every) == 0, slow = net; end
    end
end
agent = struct('type','level','net',final,'levels',a.levels,'view',a,'hold',o.hold);
info.updates = floor(done/o.every);
end
