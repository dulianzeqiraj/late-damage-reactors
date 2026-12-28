function slow = ld_follow(slow,net,rate)
% Target network that follows the trained network at the given rate.
for i = 1:3
    slow.w{i} = slow.w{i} + rate*(net.w{i} - slow.w{i});
    slow.b{i} = slow.b{i} + rate*(net.b{i} - slow.b{i});
end
end
