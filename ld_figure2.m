function ld_figure2()
% Figure 2. Theorem 1: part of the late damage that an agent counts for common vessels, and
% its limits if only the mean and the spread of the arrival times are known.
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
c = ld_colors();  f = ld_sheet(19,7.6);
D = 10.^(-2:0.02:2);  tick = {'0.01','0.1','1','10','100'};

a = ld_panel(f,[1.6 1.5 7.4 5.2],'a','Common vessels');
patch([D fliplr(D)],[exp(-D) fliplr(1./(1 + D))],[0.93 0.93 0.93],'Parent',a,'EdgeColor','none');
plot(a,D,ld_share('store',D,1),'-','Color',c.blue,'LineWidth',2.2);
plot(a,D,ld_share('stores',D,1,3),'-','Color',c.green,'LineWidth',2);
plot(a,D,ld_share('dispersion',D,1,10),'-.','Color',c.purple,'LineWidth',2);
plot(a,D,ld_share('delay',D,1),'-','Color',c.black,'LineWidth',2.2);
plot(a,D,bypass(D),'--','Color',c.orange,'LineWidth',2);
set(a,'XScale','log','XLim',[0.01 100],'YLim',[0 1],'XTick',10.^(-2:2),'XTickLabel',tick,'YTick',0:0.2:1);
ld_axes(a,'Mean arrival time / look-ahead time, {\itDa}','Share \phi');
ld_keys(a,0.03,0.52,0.098,{'stirred tank',c.blue,'-','',''; 'three tanks',c.green,'-','',''; ...
    'plug flow',c.black,'-','',''; 'tank with bypass',c.orange,'--','',''; 'dispersion, {\itPe} = 10',c.purple,'-.','',''});

% (b) vessels with the same mean time and the same spread
a = ld_panel(f,[11.0 1.5 7.4 5.2],'b','Vessels with the same mean and spread');
D = 0:0.02:8;  x = 0.3;  b = sqrt(x);
low = exp(-D);  top = ld_share('most',D,1,x);
Pe = fzero(@(P) 2/P - 2/P^2*(1 - exp(-P)) - x,[1 100]);
patch([D fliplr(D)],[low fliplr(top)],[0.93 0.93 0.93],'Parent',a,'EdgeColor','none');
plot(a,D,top,'-','Color',c.black,'LineWidth',2);
plot(a,D,low,'--','Color',c.black,'LineWidth',2);
plot(a,D,ld_share('stores',D,1,1/x),'-','Color',c.green,'LineWidth',2);
plot(a,D,ld_share('dispersion',D,1,Pe),'-.','Color',c.purple,'LineWidth',2);
plot(a,D,exp(-(1 - b)*D)./(1 + b*D),'-','Color',c.orange,'LineWidth',2);
set(a,'XLim',[0 8],'YLim',[0 1],'XTick',0:2:8,'YTick',0:0.2:1);
ld_axes(a,'Mean arrival time / look-ahead time, {\itDa}','Share \phi');
ld_keys(a,0.36,0.93,0.098,{'upper limit',c.black,'-','',''; 'tanks in series',c.green,'-','',''; ...
    'dispersion',c.purple,'-.','',''; 'plug flow and tank',c.orange,'-','',''; 'lower limit, plug flow',c.black,'--','',''});
ld_print(f,fullfile(here,'figures'),'Figure_2');
end

function y = bypass(D)
% Stirred tank past which 20 per cent of the flow runs, with the same mean time.
y = 0.2 + 0.8./(1 + D/0.8);
end
