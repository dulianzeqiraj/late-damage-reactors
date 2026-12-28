function q = ld_quantile(x,p)
% Quantiles of the values x, with straight lines between the ordered values.
x = sort(x(:)');  n = numel(x);
t = min(max(p*n + 0.5,1),n);  i = floor(t);
q = x(i) + (t - i).*(x(min(i+1,n)) - x(i));
end
