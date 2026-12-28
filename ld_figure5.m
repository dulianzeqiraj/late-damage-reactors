function ld_figure5()
% Figure 5. Measured tracer curves of small reactors: examples, share of the late damage, and
% its difference from the formulas of ideal vessels.
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
c = ld_colors();  f = ld_sheet(19,14.6);
r = ld_load(fullfile(here,'results'),'tracer');
kind = {'fluidized bed','plate','tube','tanks 100 rpm','tanks 1200 rpm'};
name = {'fluidized bed','plate reactor','tube','stirred tanks','stirred tanks'};
shade = {c.blue,c.orange,c.green,c.purple,c.purple};  mark = {'o','s','^','d','d'};

% (a) outlet curves of three tests, time divided by the mean
a = ld_panel(f,[1.6 8.8 7.4 4.9],'a','Tracer that has left, three tests');
tone = {c.orange,c.green,c.blue};
for i = 1:3, plot(a,r.sample(i).time(:)',r.sample(i).out(:)','-','Color',tone{i},'LineWidth',2.2); end
set(a,'XLim',[0 3],'YLim',[0 1.05],'XTick',0:0.5:3,'YTick',0:0.2:1);
ld_axes(a,'Time / mean residence time','Part of the tracer');
ld_keys(a,0.52,0.42,0.11,{name{2},c.orange,'-','',''; name{3},c.green,'-','',''; name{1},c.blue,'-','',''});

% (b) range and median of the shares for six ratios of the times
a = ld_panel(f,[11.0 8.8 7.4 4.9],'b','Share if the damage arrives like the tracer');
D = 10.^(-1:0.02:1.1);
patch([D fliplr(D)],[exp(-D) fliplr(1./(1 + D))],[0.93 0.93 0.93],'Parent',a,'EdgeColor','none');
plot(a,D,1./(1 + D),'-','Color',c.gray,'LineWidth',1.6);  plot(a,D,exp(-D),'--','Color',c.black,'LineWidth',1.6);
for i = [2 1 3 4 5]
    k = strcmp(r.vessel,kind{i});
    for j = 1:numel(r.Da)
        y = r.share(j,k);  dx = 0.045*(find([2 1 3 4 5] == i) - 2);  if i > 3, dx = 0.09; end
        plot(a,r.Da(j)*exp(dx)*[1 1],[min(y) max(y)],'-','Color',shade{i},'LineWidth',2.6);
        plot(a,r.Da(j)*exp(dx),median(y),mark{i},'MarkerSize',5.5,'MarkerFaceColor',shade{i},'MarkerEdgeColor','w','LineWidth',0.5);
    end
end
set(a,'XScale','log','XLim',[0.2 10],'YLim',[0 1],'XTick',[0.25 0.5 1 2 4 8],'XTickLabel',{'0.25','0.5','1','2','4','8'},'YTick',0:0.2:1,'XMinorTick','off');
ld_axes(a,'Mean arrival time / look-ahead time, {\itDa}','Share \phi');
ld_keys(a,0.50,0.93,0.098,{'stirred tank',c.gray,'-','',''; 'plug flow',c.black,'--','',''; name{1},c.blue,'','o',c.blue; ...
    name{2},c.orange,'','s',c.orange; name{3},c.green,'','^',c.green; name{4},c.purple,'','d',c.purple});

% (c) measured share against the spread
a = ld_panel(f,[1.6 1.5 7.4 4.9],'c','Share at {\itDa} = 2 against the spread');
j = find(r.Da == 2);  x = 0:0.005:1;
top = ld_share('most',2,1,x);
patch([x fliplr(x)],[exp(-2)*ones(size(x)) fliplr(top)],[0.93 0.93 0.93],'Parent',a,'EdgeColor','none');
plot(a,x,top,'-','Color',c.black,'LineWidth',1.6);  plot(a,[0 1],exp(-2)*[1 1],'--','Color',c.black,'LineWidth',1.6);
plot(a,x(2:end),ld_share('stores',2,1,1./x(2:end)),'-','Color',c.gray,'LineWidth',2);
for i = [2 1 3 4 5]
    k = strcmp(r.vessel,kind{i});
    plot(a,r.spread(k),r.share(j,k),mark{i},'MarkerSize',4.6,'MarkerFaceColor',shade{i},'MarkerEdgeColor','w','LineWidth',0.3);
end
set(a,'XLim',[0 0.7],'YLim',[0.1 0.45],'XTick',0:0.1:0.7,'YTick',0.1:0.1:0.4);
ld_axes(a,'Variance / square of the mean time','Share \phi');
ld_keys(a,0.04,0.93,0.105,{'upper limit',c.black,'-','',''; 'tanks in series',c.gray,'-','',''; 'plug flow',c.black,'--','',''});

% (d) largest difference between the measured shares and four formulas
a = ld_panel(f,[11.0 1.5 7.4 4.9],'d','Largest error of simple formulas');
y = [r.tank(:)'; r.plug(:)'; r.tanks(2,:); r.axial(2,:)];  tone = {c.gray,c.black,c.yellow,c.blue};  shape = {'o','s','^','d'};
for i = 1:4, plot(a,r.Da(:)',y(i,:),['-' shape{i}],'Color',tone{i},'LineWidth',1.8,'MarkerSize',6,'MarkerFaceColor',tone{i},'MarkerEdgeColor',tone{i}); end
set(a,'XScale','log','XLim',[0.2 10],'YLim',[0 0.25],'XTick',[0.25 0.5 1 2 4 8],'XTickLabel',{'0.25','0.5','1','2','4','8'},'YTick',0:0.05:0.25,'XMinorTick','off');
ld_axes(a,'Mean arrival time / look-ahead time, {\itDa}','Difference of the shares');
ld_keys(a,0.04,0.93,0.105,{'stirred tank',tone{1},'-','o',tone{1}; 'plug flow',tone{2},'-','s',tone{2}; ...
    'tanks in series',tone{3},'-','^',tone{3}; 'dispersion',tone{4},'-','d',tone{4}});
ld_print(f,fullfile(here,'figures'),'Figure_5');
end
