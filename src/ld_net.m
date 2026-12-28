function [net,s] = ld_net(size,last,s)
% Network with two hidden layers of rectified units and a linear output.
%   size   number of inputs, first layer, second layer, outputs
%   last   factor on the starting weights of the last layer
%   s      states of the random numbers (6 x n)
net.w = cell(1,3);  net.b = cell(1,3);
for i = 1:3
    k = size(i+1)*size(i);  u = zeros(1,0);
    while numel(u) < k
        [v,s] = ld_rand(s);  u = [u v];  %#ok<AGROW>
    end
    net.w{i} = reshape(ld_normal(u(1:k)),size(i+1),size(i))*sqrt(2/size(i));
    net.b{i} = zeros(size(i+1),1);
end
net.w{3} = last*net.w{3};
net.step = 0;
for i = 1:3
    net.mw{i} = 0*net.w{i};  net.vw{i} = 0*net.w{i};      % running means of the gradient and its square
    net.mb{i} = 0*net.b{i};  net.vb{i} = 0*net.b{i};
end
end
