function ld_figure8()
% Figure 8. Steady state of the reactor against the look-ahead time of its agent, without and with
% the charge. Curves: agents without learning errors, symbols: trained agents.
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
c = ld_colors();  f = ld_sheet(19,14.6);
r = ld_load(fullfile(here,'results'),'steady');  t = ld_load(fullfile(here,'results'),'reactor');
q = {'T','w','active','profit'};
unit = {'Temperature (^{\circ}C)','Fresh catalyst (t/d)','Mean activity of the catalyst','Profit (1000 USD/d)'};
low = [460 0 0 0];  high = [540 2.5 1 60];  step = [20 0.5 0.2 10];
place = [1.8 8.8; 11.2 8.8; 1.8 1.5; 11.2 1.5];
way = {'dqn','td3','ppo'};  mark = {'o','^','s'};
zero = 0.13;                                                    % place of the agents without any look-ahead time
look = r.look(:)';  set_of = {'usual','daily','far','charged','present'};
at = [look(1) look(2) look(2)*1.5 look(1) zero];  shade = {c.orange,c.orange,c.orange,c.blue,c.blue};
for p = 1:4
    a = ld_panel(f,[place(p,:) 7.2 4.9],char(96 + p),'');
    plot(a,[0.1 3000],r.best.(q{p})*[1 1],'-','Color',c.blue,'LineWidth',2);
    k = r.curve.look >= 0.35;
    plot(a,r.curve.look(k),r.curve.(q{p})(k),'-','Color',c.orange,'LineWidth',2);
    for g = 1:5
        for w = 1:3
            y = ld_pick(t.sets,set_of{g},way{w}).(q{p});
            plot(a,at(g)*exp(0.16*(w - 2))*ones(size(y)),y,mark{w},'MarkerSize',5.5,'MarkerFaceColor',shade{g},'MarkerEdgeColor','w','LineWidth',0.6);
        end
    end
    set(a,'XScale','log','XLim',[0.1 1000],'YLim',[low(p) high(p)],'XTick',[zero 1 10 100 1000],'XTickLabel',{'0','1','10','100','1000'}, ...
        'YTick',low(p):step(p):high(p),'XMinorTick','off');
    ld_axes(a,'Look-ahead time (days)',unit{p});
    if p == 4, ld_keys(a,0.47,0.36,0.105,{'usual training',c.orange,'-','o',c.orange; 'with the charge',c.blue,'-','o',c.blue}); end
end
ld_print(f,fullfile(here,'figures'),'Figure_8');
end
