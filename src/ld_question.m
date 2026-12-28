function ld_question(a,pos,words,shade,edge)
% Rhombus with a question at pos = [x y width height] in cm.
patch(pos(1) + pos(3)*[0 0.5 1 0.5],pos(2) + pos(4)*[0.5 1 0.5 0],shade,'Parent',a,'EdgeColor',edge,'LineWidth',1.1);
ld_lines(a,pos(1) + pos(3)/2,pos(2) + pos(4)/2,words);
end
