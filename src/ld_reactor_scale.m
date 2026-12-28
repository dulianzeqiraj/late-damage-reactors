function [T,w] = ld_reactor_scale(a,v)
% Temperature (deg C) and exchange (t/d) for the scaled decisions v.
T = mean(a.range_T) + diff(a.range_T)/2*v(1,:);
w = mean(a.range_w) + diff(a.range_w)/2*v(2,:);
end
