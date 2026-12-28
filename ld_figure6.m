function ld_figure6()
% Figure 6. Agents at the cracking unit with the usual training, with the charge and
% with other look-ahead times: residue fraction, metal on the catalyst, difference
% of cost in a test of a given length, total cost.
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
c = ld_colors();  f = ld_sheet(19,15.4);
r = ld_load(fullfile(here,'results'),'cracker');
group = {'usual','daily','charged'};  shade = {c.orange,c.green,c.blue};

% (a) residue fraction in the last week, mean of the 15 agents of each group
a = ld_panel(f,[1.9 9.0 7.2 5.2],'a','Residue in the feed, last week');
t = (0:167)/24;
plot(a,t,r.week.top(:)','-','Color',c.black,'LineWidth',1);
for i = 1:3, plot(a,t,r.week.(group{i})(:)','-','Color',shade{i},'LineWidth',1.8); end
set(a,'XLim',[0 7],'YLim',[0 36],'XTick',0:7,'YTick',0:10:30);
ld_axes(a,'Time (days)','Residue fraction (%)');
ld_keys(a,0.05,0.24,0.095,{'best fraction of the hour',c.black,'-','',''; 'usual training',c.orange,'-','',''});

% (b) metal on the catalyst: mean and range of the agents
a = ld_panel(f,[11.4 9.0 7.2 5.2],'b','Metal on the catalyst');
w = (1:156) - 0.5;
for i = 1:3
    y = r.metal.(group{i});
    patch([w fliplr(w)],[y(1,:) fliplr(y(3,:))],0.7 + 0.3*shade{i},'Parent',a,'EdgeColor','none');
end
for i = 1:3, plot(a,w,r.metal.(group{i})(2,:),'-','Color',shade{i},'LineWidth',1.8); end
set(a,'XLim',[0 156],'YLim',[0 3500],'XTick',0:26:156,'YTick',0:500:3500);
ld_axes(a,'Time (weeks)','Metal (g/t)');
ld_keys(a,0.05,0.30,0.095,{'usual training',c.orange,'-','',''; 'decisions for a day',c.green,'-','',''; 'with the charge',c.blue,'-','',''});

% (c) difference of the mean cost in tests of different length
a = ld_panel(f,[1.9 1.6 7.2 5.2],'c','Usual training minus charge, mean of a test');
n = 1:numel(r.trial.gap);  low = -3.5;
patch([0 52 52 0],[low low 0 0],[0.93 0.93 0.93],'Parent',a,'EdgeColor','none');
plot(a,[0 52],[0 0],'-','Color',c.black,'LineWidth',0.8);
plot(a,n,r.trial.gap_law(:)','-','Color',c.gray,'LineWidth',3);
plot(a,n,r.trial.gap(:)','-','Color',c.orange,'LineWidth',1.8);
plot(a,n,r.trial.whole(:)','--','Color',c.orange,'LineWidth',1.8);
plot(a,r.trial.law/7*[1 1],[low 3],':','Color',c.black,'LineWidth',1.2);
set(a,'XLim',[0 52],'YLim',[low 3],'XTick',0:13:52,'YTick',-3:3);
ld_axes(a,'Length of the test (weeks)','Cost difference (1000 USD/d)');
ld_keys(a,0.40,0.46,0.090,{'agents',c.orange,'-','',''; 'formula',c.gray,'-','',''; 'metal left counted',c.orange,'--','',''});
text(50.5,-2.75,{'the agents that ignore','the metal look better'},'Parent',a,'HorizontalAlignment','right','FontSize',8.5,'Color',c.black);

% (d) total cost of all agents
a = ld_panel(f,[13.9 1.6 4.6 5.2],'d','All agents');
row = {'usual','charged','daily','far','linked','linked_charged'};
name = {'usual training','with the charge','decisions for a day','look-ahead 99 days','changes cost, usual','changes cost, charge'};
y = [8.6 7.2 5.8 4.4 2.6 1.2];
plot(a,r.rules.best.total*[1 1],[3.6 9.4],'-','Color',c.black,'LineWidth',1);
plot(a,r.linked.rules.best.total*[1 1],[0.4 3.4],'-','Color',c.black,'LineWidth',1);
mark = {'o','^','s'};  way = {'dqn','td3','ppo'};  shade = {c.orange,c.blue,c.green,c.purple,c.orange,c.blue};
for i = 1:numel(row)
    for w = 1:3
        s = ld_pick(r.sets,row{i},way{w});  x = sort(s.cost);         % symbols that overlap lie in one order
        ld_dot(a,x,(y(i) + 0.38*(2 - w))*ones(size(x)),mark{w},shade{i},false(size(x)),4.6);
    end
end
set(a,'XLim',[11.4 14.8],'YLim',[0.4 9.4],'XTick',12:14,'YTick',fliplr(y),'YTickLabel',fliplr(name),'XMinorTick','off');
ld_axes(a,'Total cost (1000 USD/d)','');
ld_print(f,fullfile(here,'figures'),'Figure_6');
end
