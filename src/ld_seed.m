function s = ld_seed(n,first)
% States of the generator for n streams. They are drawn one after the other
% from a master stream that starts at the number first.
state = [first; 12345; 12345; first; 12345; 12345];
for i = 1:20
    [u,state] = ld_rand(state);  %#ok<ASGLU>
end
s = zeros(6,n);
for i = 1:6*n
    [u,state] = ld_rand(state);
    s(i) = floor(u*4294944000) + 1;
end
end
