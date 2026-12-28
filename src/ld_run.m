function [y,h1,h2] = ld_run(net,x)
% Output of the network for the columns of x, and the two hidden layers.
h1 = max(net.w{1}*x + net.b{1},0);
h2 = max(net.w{2}*h1 + net.b{2},0);
y = net.w{3}*h2 + net.b{3};
end
