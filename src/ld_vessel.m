function ld_vessel(a,pos,shade,bed,level)
% Upright vessel with round ends in the axes a, filled with catalyst up to a level.
%   pos    [x y width height] in cm
%   shade  colour of the empty part, bed  colour of the catalyst
%   level  part of the height that is filled, 0 to 1
t = linspace(0,pi,41);  h = 0.22*pos(3);              % height of a round end
x = pos(1) + pos(3)/2;  r = pos(3)/2;
X = [x + r*cos(t), x - r*cos(t)];
Y = [pos(2) + pos(4) - h + h*sin(t), pos(2) + h - h*sin(t)];
patch(X,Y,shade,'Parent',a,'EdgeColor','none');
top = pos(2) + level*pos(4);
patch([x - r, x - r*cos(t), x + r],[top, pos(2) + h - h*sin(t), top],bed,'Parent',a,'EdgeColor','none');
plot(a,[X X(1)],[Y Y(1)],'-','Color',[0.25 0.25 0.25],'LineWidth',1.2);
end
