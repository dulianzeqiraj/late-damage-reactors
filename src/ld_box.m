function ld_box(a,pos,words,shade,edge)
% Box with rounded corners at pos = [x y width height] in cm and centred words
% (cell of lines). a: axes whose units are centimetres.
r = 0.22;  t = linspace(0,pi/2,12);
x = [pos(3)-r+r*cos(t), r-r*sin(t), r-r*cos(t), pos(3)-r+r*sin(t)];
y = [pos(4)-r+r*sin(t), pos(4)-r+r*cos(t), r-r*sin(t), r-r*cos(t)];
patch(pos(1) + x,pos(2) + y,shade,'Parent',a,'EdgeColor',edge,'LineWidth',1.1);
ld_lines(a,pos(1) + pos(3)/2,pos(2) + pos(4)/2,words);
end
