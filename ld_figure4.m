function ld_figure4()
% Figure 4. Agents trained on simple stores against Theorem 1: mean arrival times, other
% settings, and the extra cost.
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
c = ld_colors();  f = ld_sheet(19,14.6);
r = ld_load(fullfile(here,'results'),'store');  s = r.sets;
way = {'dqn','td3','ppo'};  shade = {c.blue,c.orange,c.green};  mark = {'o','^','s'};
look = -1/24/log(0.99);

% (a) share against the mean arrival time
a = ld_panel(f,[1.6 8.8 16.8 4.9],'a','Share of the late damage that agents with a look-ahead time of 4.1 days count');
T = 10.^linspace(log10(0.8),log10(80),200);
plot(a,T,ld_share('store',T,look),'-','Color',c.black,'LineWidth',2.2);
for w = 1:3
    for i = find(strcmp({s.group},'one') & strcmp({s.way},way{w}))
        n = numel(s(i).share);
        plot(a,s(i).T*exp(0.055*(w - 2))*ones(1,n),s(i).share,mark{w},'MarkerSize',7,'MarkerFaceColor',shade{w},'MarkerEdgeColor','w','LineWidth',0.7);
    end
end
set(a,'XScale','log','XLim',[0.8 80],'YLim',[0 1],'XTick',[1 2 4 8 16 32 64], ...
    'XTickLabel',{'1','2','4','8','16','32','64'},'YTick',0:0.2:1,'XMinorTick','off');
ld_axes(a,'Mean arrival time of the damage (days)','Share \phi');
ld_keys(a,0.62,0.92,0.105,{'first-order reactant in a stirred tank',c.black,'-','',''; 'DQN, five training runs each',c.blue,'','o',c.blue; ...
    'TD3',c.orange,'','^',c.orange; 'PPO',c.green,'','s',c.green});

% (b) all sets against the formula, mean of each set
group = {'one','three','discount','updates','unseen'};
name = {'one store, as in (a)','three stores in series','other discount factor','few updates','store not measured'};
z = {c.gray,c.green,c.blue,c.orange,c.purple};  m = {'o','d','o','^','s'};
a = ld_panel(f,[1.6 1.5 7.4 4.9],'b','All settings');
plot(a,[0 1],[0 1],'-','Color',c.black,'LineWidth',1.4);
for g = 1:5
    for i = find(strcmp({s.group},group{g}))
        plot(a,s(i).expected,mean(s(i).share),m{g},'MarkerSize',6.5,'MarkerFaceColor',z{g},'MarkerEdgeColor','w','LineWidth',0.6);
    end
end
set(a,'XLim',[-0.03 1.02],'YLim',[-0.04 1.2],'XTick',0:0.2:1,'YTick',0:0.2:1.2);
ld_axes(a,'Share \phi from Theorem 1','Share of the agents');
rows = cell(5,5);
for g = 1:5, rows(g,:) = {name{g},z{g},'',m{g},z{g}}; end
ld_keys(a,0.03,0.95,0.085,rows);

% (c) extra cost, divided by that of an agent that counts nothing
a = ld_panel(f,[11.0 1.5 7.4 4.9],'c','Extra cost');
x = 0:0.01:1;  plot(a,x,(1 - x).^2,'-','Color',c.black,'LineWidth',2);
for w = 1:3
    for i = find(strcmp({s.group},'one') & strcmp({s.way},way{w}))
        plot(a,s(i).expected,mean(s(i).loss),mark{w},'MarkerSize',7,'MarkerFaceColor',shade{w},'MarkerEdgeColor','w','LineWidth',0.7);
    end
end
set(a,'XLim',[0 1],'YLim',[0 1],'XTick',0:0.2:1,'YTick',0:0.2:1);
ld_axes(a,'Share \phi from Theorem 1','Extra cost / extra cost for \phi = 0');
ld_keys(a,0.52,0.92,0.105,{'formula',c.black,'-','',''; 'DQN',c.blue,'','o',c.blue; 'TD3',c.orange,'','^',c.orange; 'PPO',c.green,'','s',c.green});
ld_print(f,fullfile(here,'figures'),'Figure_4');
end
