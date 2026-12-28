function v = ld_rule(rule,x,s)
% Decision of a rule or a trained agent.
%   rule.type  'level' network with one worth per level, 'direct' network with the decision
%              itself, 'table' rule of the reactor on a grid of feeds and activities with equal steps
%   x, s       inputs of the network (ld_see) and state of the system
switch rule.type
    case 'level'
        [~,i] = min(ld_run(rule.net,x),[],1);
        v = rule.levels(:,i);
    case 'direct'
        v = min(max(ld_run(rule.net,x),rule.low),rule.high);
    case 'table'
        [i,p] = place(rule.active,s.active);  [j,q] = place(rule.feed,s.feed);
        k = i + (j - 1)*numel(rule.active);  l = k + numel(rule.active);
        f = @(X) (1 - q).*((1 - p).*X(k) + p.*X(k + 1)) + q.*((1 - p).*X(l) + p.*X(l + 1));
        v = [f(rule.T); f(rule.w)];
end
end

function [i,p] = place(grid,x)
% Position of x between the points i and i + 1 of a grid with equal steps.
n = numel(grid);
p = min(max((x - grid(1))/(grid(2) - grid(1)),0),n - 1);
i = min(floor(p),n - 2) + 1;  p = p - i + 1;
end
