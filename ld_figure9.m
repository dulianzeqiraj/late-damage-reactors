function ld_figure9()
% Figure 9. Other reactors, wrong prices, and prices from a wrong model.
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
c = ld_colors();  f = ld_sheet(19,7.4);
r = ld_load(fullfile(here,'results'),'steady');
part = @(x) deal(ld_quantile(x(:)',0:0.01:1),0:0.01:1);

% (a) 500 random reactors: part of the best profit that is reached
a = ld_panel(f,[1.7 1.5 4.2 4.8],'a','500 other reactors');
[x,y] = part(r.sweep.usual);    plot(a,100*x,100*y,'-','Color',c.orange,'LineWidth',2.2);
[x,y] = part(r.sweep.daily);    plot(a,100*x,100*y,'-','Color',c.green,'LineWidth',2.2);
[x,y] = part(r.sweep.charged);  plot(a,100*[0 x(1) x],100*[0 0 y],'-','Color',c.blue,'LineWidth',2.2);
set(a,'XLim',[0 104],'YLim',[0 100],'XTick',0:25:100,'YTick',0:25:100);
ld_axes(a,'Profit (% of the best)','Reactors below (%)');
ld_keys(a,0.04,0.93,0.105,{'hourly',c.orange,'-','',''; 'daily',c.green,'-','',''; 'charge',c.blue,'-','',''});

% (b) price wrong by a factor, one-step decisions at the reactor of Table A.2
a = ld_panel(f,[8.2 1.5 4.2 4.8],'b','Wrong price');
x = r.wrong.factor(:)';  y = 100*r.wrong.profit(:)'/r.best.profit;
plot(a,[0 2.5],100*r.usual.profit/r.best.profit*[1 1],'--','Color',c.orange,'LineWidth',1.6);
plot(a,x,y,'-','Color',c.blue,'LineWidth',2.2);
plot(a,1,100,'o','MarkerSize',7,'MarkerFaceColor',c.blue,'MarkerEdgeColor','w','LineWidth',0.6);
set(a,'XLim',[0 2.5],'YLim',[0 104],'XTick',0:0.5:2.5,'YTick',0:25:100);
ld_axes(a,'Price / right price','Profit (% of the best)');
text(2.45,46,'usual training','Parent',a,'Color',c.orange,'HorizontalAlignment','right','VerticalAlignment','middle');
text(2.45,81,'charge','Parent',a,'Color',c.blue,'HorizontalAlignment','right','VerticalAlignment','middle');

% (c) price or set points from 500 wrong models: loss at the true reactor
a = ld_panel(f,[14.5 1.5 4.2 4.8],'c','Wrong process model');
[x,y] = part(r.model.points);   plot(a,max(100*x,1e-4),100*y,'-','Color',c.purple,'LineWidth',2.2);
[x,y] = part(r.model.charged);  plot(a,max(100*x,1e-4),100*y,'-','Color',c.blue,'LineWidth',2.2);
set(a,'XScale','log','XLim',[0.001 10],'YLim',[0 100],'XTick',10.^(-3:1),'XTickLabel',{'0.001','0.01','0.1','1','10'},'YTick',0:25:100,'XMinorTick','off');
ld_axes(a,'Lost profit (%)','Models below (%)');
text(0.0014,52,'its price','Parent',a,'Color',c.blue,'VerticalAlignment','middle');
text(0.42,30,'set points','Parent',a,'Color',c.purple,'VerticalAlignment','middle');
ld_print(f,fullfile(here,'figures'),'Figure_9');
end
