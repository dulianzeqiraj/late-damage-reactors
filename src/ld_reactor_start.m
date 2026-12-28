function s = ld_reactor_start(u)
% States of the reactor at the start, one for each column of the uniform
% random numbers u (4 x n).
s.feed = ld_normal(u(2,:));                         % departure of the feed from its mean, in standard deviations
s.active = 0.1 + 0.85*u(3,:);                       % activity of the catalyst
end
