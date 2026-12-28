function ld_figure7()
% Figure 7. Reactor over three years: temperature, exchange of catalyst, activity and profit with
% agents of the usual training, with decisions for a day and with the charge. Weekly means;
% bands show the range of the 15 agents of a group.
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
c = ld_colors();  f = ld_sheet(19,14.6);
r = ld_load(fullfile(here,'results'),'reactor');
group = {'usual','daily','charged'};  shade = {c.orange,c.green,c.blue};
name = {'usual training','decisions for a day','with the charge'};
q = {'T','w','active','profit'};
unit = {'Temperature (^{\circ}C)','Fresh catalyst (t/d)','Mean activity of the catalyst','Profit (1000 USD/d)'};
low = [460 0 0 0];  high = [560 2 0.8 70];  step = [20 0.5 0.2 10];
place = [1.8 8.8; 11.2 8.8; 1.8 1.5; 11.2 1.5];
w = (1:156) - 0.5;
for p = 1:4
    a = ld_panel(f,[place(p,:) 7.2 4.9],char(96 + p),'');
    for i = 1:3
        y = r.weekly.(group{i}).(q{p});
        patch([w fliplr(w)],[y(1,:) fliplr(y(3,:))],0.7 + 0.3*shade{i},'Parent',a,'EdgeColor','none');
    end
    for i = 1:3, plot(a,w,r.weekly.(group{i}).(q{p})(2,:),'-','Color',shade{i},'LineWidth',1.8); end
    plot(a,w,r.weeks.(q{p})(1,:),'--','Color',c.black,'LineWidth',1.4);
    set(a,'XLim',[0 156],'YLim',[low(p) high(p)],'XTick',0:26:156,'YTick',low(p):step(p):high(p));
    ld_axes(a,'Time (weeks)',unit{p});
    if p == 1
        ld_keys(a,0.42,0.93,0.095,{name{1},shade{1},'-','',''; name{2},shade{2},'-','',''; name{3},shade{3},'-','',''; 'best rule',c.black,'--','',''});
    end
end
ld_print(f,fullfile(here,'figures'),'Figure_7');
end
