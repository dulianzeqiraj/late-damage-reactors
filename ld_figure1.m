function ld_figure1()
% Figure 1. Reactor with a slow catalyst exchange that a learning agent runs, and the late
% damage of one load with the weight that the agent gives to it.
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
c = ld_colors();  f = ld_sheet(19,8.0);  dark = [0.25 0.25 0.25];
small = {'FontSize',9,'VerticalAlignment','middle'};
s = ld_load(fullfile(here,'results'),'steady');

% (a) reactor, exchange of catalyst, agent and optimizer, lengths in cm
a = ld_panel(f,[0.4 0.4 9.9 6.4],'a','Reactor with exchange of catalyst');
set(a,'XLim',[0 9.9],'YLim',[0 6.4],'Visible','off');
bed = [0.93 0.86 0.72];  empty = [0.96 0.97 0.98];  grain = [0.62 0.44 0.20];
ld_vessel(a,[2.35 1.35 2.1 3.5],empty,bed,0.66);
u = ld_rand(ld_seed(90,3));  v = ld_rand(ld_seed(90,4));
plot(a,2.47 + 1.86*u,1.72 + 1.80*v,'.','Color',grain,'MarkerSize',7);
ld_arrow(a,[0.10 2.33],[1.95 1.95],dark);
ld_arrow(a,[3.40 3.40],[4.86 5.85],dark);
ld_arrow(a,[0.10 2.33],[3.45 3.45],c.green);
ld_arrow(a,[3.40 3.40],[1.34 0.35],grain);
text(0.10,2.20,'feed A','Parent',a,small{:});
text(3.58,5.66,'product B,','Parent',a,small{:});  text(3.58,5.31,'by-product C','Parent',a,small{:});
text(0.10,4.04,'fresh catalyst,','Parent',a,small{:},'Color',c.green);  text(0.10,3.71,'amount {\itw}','Parent',a,small{:},'Color',c.green);
text(3.58,0.72,'aged catalyst','Parent',a,small{:},'Color',grain);
text(3.40,4.16,'activity {\ita}','Parent',a,small{:},'HorizontalAlignment','center');
ld_box(a,[6.0 3.85 3.7 1.75],{'Learning agent:','sets {\itT} and {\itw}','every hour'},1 - 0.16*(1 - c.blue),c.blue);
ld_box(a,[6.0 0.75 3.7 1.75],{'Steady-state optimizer:','price {\bf\itp} of','the slow states'},1 - 0.16*(1 - c.orange),c.orange);
ld_arrow(a,[6.0 4.50],[4.15 4.15],c.blue);
ld_arrow(a,[7.85 7.85],[2.50 3.83],c.orange);
text(8.02,3.17,'charge','Parent',a,small{:},'Color',c.orange);
text(5.24,4.40,'{\itT}, {\itw}','Parent',a,small{:},'Color',c.blue,'HorizontalAlignment','center');

% (b) one load that stays in the bed, for the mean life of the activity at the best steady state
a = ld_panel(f,[12.0 1.4 6.5 5.4],'b','Late damage of one load');
m = s.best.life;  look = -1/24/log(0.99);  t = 0:0.1:150;
patch([0 t t(end)],[0 exp(-t/m) 0],[0.96 0.84 0.76],'Parent',a,'EdgeColor','none');
patch([0 t t(end)],[0 exp(-t/m - t/look) 0],0.45 + 0.55*c.blue,'Parent',a,'EdgeColor','none');
plot(a,t,exp(-t/m),'-','Color',c.orange,'LineWidth',2.2);
plot(a,t,exp(-t/look),'-','Color',c.blue,'LineWidth',2.2);
set(a,'XLim',[0 150],'YLim',[0 1.05],'XTick',0:30:150,'YTick',0:0.2:1);
ld_axes(a,'Days after the load','Relative size');
text(149,0.99,'late damage: arrives like a tracer','Parent',a,small{:},'HorizontalAlignment','right','Color',c.orange);
text(149,0.915,'that leaves the bed','Parent',a,small{:},'HorizontalAlignment','right','Color',c.orange);
text(149,0.76,'weight of the agent: falls like','Parent',a,small{:},'HorizontalAlignment','right','Color',c.blue);
text(149,0.685,'a first-order reactant','Parent',a,small{:},'HorizontalAlignment','right','Color',c.blue);
text(149,0.53,'blue area: the part that','Parent',a,small{:},'HorizontalAlignment','right');
text(149,0.455,sprintf('the agent counts (%.0f%%)',100/(1 + m/look)),'Parent',a,small{:},'HorizontalAlignment','right');
ld_print(f,fullfile(here,'figures'),'Figure_1');
end
