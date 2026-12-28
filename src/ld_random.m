function [x,z] = ld_random(n,low,high,z)
% n random numbers between low and high, the same chance for equal ratios.
u = zeros(1,n);
for i = 1:n, [u(i),z] = ld_rand(z); end
x = low*(high/low).^u;
end
