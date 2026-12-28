function [dw,db,dx] = ld_back(net,x,h1,h2,g)
% Gradients with respect to weights, thresholds and inputs, when g is the
% gradient with respect to the output (one column per case).
dw = cell(1,3);  db = cell(1,3);
dw{3} = g*h2';  db{3} = sum(g,2);
g = (net.w{3}'*g).*(h2 > 0);
dw{2} = g*h1';  db{2} = sum(g,2);
g = (net.w{2}'*g).*(h1 > 0);
dw{1} = g*x';   db{1} = sum(g,2);
dx = net.w{1}'*g;
end
