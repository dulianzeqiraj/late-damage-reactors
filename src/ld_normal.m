function z = ld_normal(u)
% Normal random numbers from uniform ones.
z = -sqrt(2)*erfcinv(2*u);
end
