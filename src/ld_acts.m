function r = ld_acts(a,agent,seed)
% Price on which a trained agent acts in the model ld_store, from its cuts in 60 days
% after 4 days of running in, with 32 copies. With the cost v^2/2 the best cut v
% equals the price.
%   price  mean cut
%   loss   extra cost over the best rule, divided by that of an agent that counts no damage
n = 32;  z = ld_seed(5*n,seed);  [u,z] = ld_rand(z);
s = ld_start(a,reshape(u(1:4*n),4,n));  s.store(:) = 0.8;
m = 0;  w = 0;                                     % sums of the cuts and of their squares
for t = 1:24*64
    [u,z] = ld_rand(z);  before = s;
    v = ld_rule(agent,ld_see(a,s),s);
    [s,~,q] = ld_move(a,s,v,ld_normal(u(1:n)));
    if t > 96
        d = 1 + 0.35*sin(2*pi*(before.hour - 7)/24) + before.e;            % load that is wanted
        m = m + sum(d - q);  w = w + sum((d - q).^2);
    end
end
k = n*24*60;
r.price = m/k;
r.loss = (w/k - 2*a.P*r.price + a.P^2)/a.P^2;
end
