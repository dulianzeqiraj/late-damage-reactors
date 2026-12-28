function [agent,info] = ld_td3(a,o)
% Twin delayed deterministic policy gradient (Fujimoto et al., 2018).
% Other settings as in ld_dqn.
%   follow  rate of the slow target updates, made after every second gradient step
%   noise   standard deviation of the random part of the decisions, as a part of half the range
%   guard   cost of a request that the plant cannot meet or does not need, for the
%           square of the difference
% A decision outside its range is cut to the limit, and its gradient is replaced by
% one that leads back to the range.
M = o.copies;  B = 256;  room = 2e5;  n = numel(a.first);  S = max(2,o.steps);
width = (a.high - a.low)/2;  mid = (a.high + a.low)/2;
further = 8*M + 2*S*B;                                  % random numbers of the second decision follow here
z = ld_seed(further + (n - 1)*(M + S*B),o.seed);
[actor,z] = ld_net([a.inputs 64 64 n],0.1,z);  actor.b{3}(:) = a.first;
[q1,z] = ld_net([a.inputs+n 64 64 1],0.1,z);
[q2,z] = ld_net([a.inputs+n 64 64 1],0.1,z);
actor0 = actor;  slow1 = q1;  slow2 = q2;
bx = zeros(a.inputs,room);  by = bx;  bv = zeros(n,room);  bc = zeros(1,room);
have = 0;  at = 0;  done = 0;  final = actor;  m = 0;  level = 0;
[u,z] = ld_rand(z);
s = ld_start(a,reshape(u(1:4*M),4,M));  x = ld_see(a,s);
for t = 1:o.length
    [u,z] = ld_rand(z);  e = [u(1:M); reshape(u(further+(1:(n-1)*M)),n-1,M)];
    if t < 0.02*o.length
        v = a.low + (a.high - a.low).*e;
    else
        v = min(max(ld_run(actor,x) + o.noise*width.*ld_normal(e),a.low),a.high);
    end
    [s,cost,q,z] = ld_hold(a,s,v,ld_normal(u(2*M+(1:M))),o.hold,z);
    if o.guard > 0, cost = cost + o.guard*sum((v - q).^2,1); end
    y = ld_see(a,s);  again = u(3*M+(1:M)) < 1/o.stay;
    k = mod(at + (0:M-1),room) + 1;  at = k(end);  have = min(room,have + M);
    bx(:,k) = x;  by(:,k) = y;  bv(:,k) = (v - mid)./width;  bc(k) = (cost - a.middle)/a.scale;
    if any(again)
        k = find(again);
        r = ld_start(a,reshape(u(4*M+(1:4*numel(k))),4,numel(k)));
        s = ld_put(s,r,k);  y(:,k) = ld_see(a,r);
    end
    x = y;
    if have < 20*B, continue, end
    rate = o.rate*(1 - 0.9*(t > 0.7*o.length));
    for step = 1:o.steps
        k = ceil(u(8*M+(step-1)*2*B+(1:B))*have);
        e = [u(8*M+(step-1)*2*B+(B+1:2*B)); reshape(u(further+(n-1)*(M+(step-1)*B)+(1:(n-1)*B)),n-1,B)];
        shake = min(max(0.2*ld_normal(e),-0.5),0.5);
        w = min(max((ld_run(actor0,by(:,k)) - mid)./width + o.noise*shake,-1),1);
        goal = bc(k) + o.gamma*max(ld_run(slow1,[by(:,k); w]),ld_run(slow2,[by(:,k); w])) - level;
        in = [bx(:,k); bv(:,k)];
        [q,h1,h2] = ld_run(q1,in);
        if o.mean, level = level + rate*mean(goal - q); end
        [dw,db] = ld_back(q1,in,h1,h2,(q - goal)/B);  q1 = ld_adam(q1,dw,db,2*rate,10);
        [q,h1,h2] = ld_run(q2,in);
        [dw,db] = ld_back(q2,in,h1,h2,(q - goal)/B);  q2 = ld_adam(q2,dw,db,2*rate,10);
        done = done + 1;
        if mod(done,2) == 0
            [v,h1,h2] = ld_run(actor,bx(:,k));  w = min(max(v,a.low),a.high);
            in = [bx(:,k); (w - mid)./width];
            [~,g1,g2] = ld_run(q1,in);
            [~,~,dx] = ld_back(q1,in,g1,g2,ones(1,B)/B);
            g = dx(a.inputs+1:end,:)./width;  out = (v - w).*g < 0;
            far = (v - w)./width.^2/B;  g(out) = far(out);   % a decision outside the range is led back
            [dw,db] = ld_back(actor,bx(:,k),h1,h2,g);
            actor = ld_adam(actor,dw,db,rate*max(width),10);
            actor0 = ld_follow(actor0,actor,o.follow);
            if t > 0.7*o.length, [final,m] = ld_mean(final,actor,m); end
            slow1 = ld_follow(slow1,q1,o.follow);  slow2 = ld_follow(slow2,q2,o.follow);
        end
    end
end
agent = struct('type','direct','net',final,'low',a.low,'high',a.high,'view',a,'hold',o.hold);
info.updates = floor(done/2);
end
