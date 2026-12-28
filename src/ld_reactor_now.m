function rule = ld_reactor_now(a,worth)
% Rule that looks at the present hour only and pays the given worth for lost activity, as a
% table for ld_rule.
rule = struct('type','table','feed',linspace(-3,3,13),'active',linspace(0.05,1,96),'hold',1);
[z,A] = meshgrid(rule.feed,rule.active);
[T,w] = ld_reactor_choice(a,A(:)',worth*ones(1,numel(A)),1 + a.spread*z(:)');
rule.T = reshape(T,size(A));  rule.w = reshape(w,size(A));
end
