function ld_figure10()
% Figure 10. Look-ahead times of agents in published studies of process plants, and the profit
% of the reactor with an agent of the same look-ahead time.
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
c = ld_colors();  f = ld_sheet(19,15.6);
r = ld_load(fullfile(here,'results'),'survey');  s = ld_load(fullfile(here,'results'),'steady');
at = [1/86400 1/1440 1/24 1 30 365];  name = {'1 second','1 minute','1 hour','1 day','1 month','1 year'};
lim = [1e-4 1500];  shade = {c.orange,c.blue};  group = {'reactors','plants'};

n = r.studies;  [~,k] = sort(r.look,'descend');
a = ld_panel(f,[5.6 6.2 12.6 8.4],'a','Look-ahead time of agents in published studies');
for t = at, plot(a,[t t],[0.3 n + 0.7],'-','Color',c.light,'LineWidth',0.8); end
for i = 1:n
    j = k(i);  t = shade{strcmp(group,r.group{j})};
    plot(a,[lim(1) r.look(j)],[i i],'-','Color',0.55 + 0.45*t,'LineWidth',1);
    plot(a,r.look(j),i,'o','MarkerSize',7,'MarkerFaceColor',t,'MarkerEdgeColor','w','LineWidth',0.6);
end
plot(a,s.best.life*[1 1],[0.3 n + 0.7],'--','Color',c.black,'LineWidth',1.4);
set(a,'XScale','log','XLim',lim,'YLim',[0.3 n + 0.7],'XTick',at,'XTickLabel',{},'YTick',1:n,'YTickLabel',r.study(k),'XMinorTick','off','FontSize',8.5);
ld_axes(a,'','');
text(0.055,19,'reactors and bioreactors','Parent',a,'Color',c.orange,'VerticalAlignment','middle','BackgroundColor','w');
text(0.055,17.9,'other units and plants','Parent',a,'Color',c.blue,'VerticalAlignment','middle','BackgroundColor','w');

a = ld_panel(f,[5.6 1.4 12.6 3.9],'b','Profit of the reactor if its agent looks equally far');
for t = at, plot(a,[t t],[0 105],'-','Color',c.light,'LineWidth',0.8); end
t = r.curve.look(:)';  y = 100*r.curve.profit(:)';
plot(a,lim,[100 100],'-','Color',c.blue,'LineWidth',2);
plot(a,t,y,'-','Color',c.orange,'LineWidth',2.2);
plot(a,s.best.life*[1 1],[0 105],'--','Color',c.black,'LineWidth',1.4);
set(a,'XScale','log','XLim',lim,'YLim',[0 105],'XTick',at,'XTickLabel',name,'YTick',0:25:100,'XMinorTick','off');
ld_axes(a,'Look-ahead time','Profit (% of the best)');
text(60,24,'mean life of','Parent',a,'VerticalAlignment','middle','BackgroundColor','w');
text(60,10,'the activity','Parent',a,'VerticalAlignment','middle','BackgroundColor','w');
text(1.6e-4,88,'with the charge','Parent',a,'Color',c.blue,'VerticalAlignment','middle');
text(1.6e-4,52,'usual training','Parent',a,'Color',c.orange,'VerticalAlignment','middle');
ld_print(f,fullfile(here,'figures'),'Figure_10');
end
