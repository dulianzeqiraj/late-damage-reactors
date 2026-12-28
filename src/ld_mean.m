function [m,n] = ld_mean(m,net,n)
% Running mean m of the weights of a network after n + 1 calls.
n = n + 1;
if n == 1, m = net; else, m = ld_follow(m,net,1/n); end
end
