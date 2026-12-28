function ld_dot(a,x,y,mark,shade,hollow,big)
% Symbols of the size big (points) at x, y: filled, or open where hollow is true.
if nargin < 7, big = 6; end
for i = 1:numel(x)
    if hollow(i)
        plot(a,x(i),y(i),mark,'MarkerSize',big,'MarkerFaceColor','w','MarkerEdgeColor',shade,'LineWidth',1.5);
    else
        plot(a,x(i),y(i),mark,'MarkerSize',big + 0.5,'MarkerFaceColor',shade,'MarkerEdgeColor','w','LineWidth',0.6);
    end
end
end
