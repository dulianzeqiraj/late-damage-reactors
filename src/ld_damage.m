function D = ld_damage(keep,stores,n)
% Content of the last of several equal stores 1 to n steps after a unit load.
%   keep  part of a store that is left after a step
D = zeros(1,n);  s = zeros(stores,1);  in = 1;
for k = 1:n
    for i = 1:stores
        s(i) = keep*s(i) + (1 - keep)*in;  in = s(i);
    end
    D(k) = s(stores);  in = 0;
end
end
