function net = ld_adam(net,dw,db,rate,limit)
% One step of the optimizer of Kingma and Ba (2015). The gradient is
% shortened when its length exceeds the limit.
net.step = net.step + 1;
a = rate*sqrt(1 - 0.999^net.step)/(1 - 0.9^net.step);
len = 0;
for i = 1:3
    len = len + sum(dw{i}(:).^2) + sum(db{i}.^2);
end
f = min(1,limit/sqrt(len + 1e-20));
for i = 1:3
    g = f*dw{i};
    net.mw{i} = 0.9*net.mw{i} + 0.1*g;
    net.vw{i} = 0.999*net.vw{i} + 0.001*g.^2;
    net.w{i} = net.w{i} - a*net.mw{i}./(sqrt(net.vw{i}) + 1e-8);
    g = f*db{i};
    net.mb{i} = 0.9*net.mb{i} + 0.1*g;
    net.vb{i} = 0.999*net.vb{i} + 0.001*g.^2;
    net.b{i} = net.b{i} - a*net.mb{i}./(sqrt(net.vb{i}) + 1e-8);
end
end
