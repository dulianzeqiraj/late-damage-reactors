function ld_graphical_abstract()
% Graphical abstract, 26 cm wide and 10.4 cm high: figures/Graphical_abstract.png.
%   left     damage that arrives like a tracer and the weight of the agent (Fig. 1b)
%   middle   share from measured tracer curves between two simple vessels (Fig. 5b)
%   right    profit of the reactor with and without the charge (Fig. 7d)
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
read = @(name) ld_load(fullfile(here,'results'),name);
size_cm = [26 10.4];  f = ld_sheet(size_cm(1),size_cm(2));
a = axes('Parent',f,'Units','centimeters','Position',[0 0 size_cm],'XLim',[0 size_cm(1)],'YLim',[0 size_cm(2)],'Visible','off');
hold(a,'on');
for x = [8.75 17.30], plot(a,[x x],[0.5 9.9],'-','Color',[0.8 0.8 0.8],'LineWidth',0.8); end
s = read('steady');
damage(f,a,0.5,s.best.life,s.look(1));
tracer(f,a,9.20,read('tracer'));
reactor(f,a,17.75,read('reactor'));
ld_print(f,fullfile(here,'figures'),'Graphical_abstract');
end

function damage(f,a,x,life,look)
% Lost activity harms the reactor for weeks; the weight of the agent falls much faster.
c = ld_colors();
heading(a,x,'A discount acts like a reaction','reactor with ageing catalyst');
b = axes('Parent',f,'Units','centimeters','Position',[x+1.05 3.85 6.65 4.45]);  hold(b,'on');
t = 0:0.25:150;  p = exp(-t/life);
patch([0 t t(end) 0],[0 p 0 0],[0.96 0.80 0.70],'Parent',b,'EdgeColor','none');
plot(b,t,p,'-','Color',c.orange,'LineWidth',2.6);
plot(b,t,exp(-t/look),'-','Color',c.blue,'LineWidth',2.6);
set(b,'XLim',[0 150],'YLim',[0 1.05],'XTick',0:50:150,'YTick',[0 0.5 1]);
style(b,'days after the decision','relative size');
words(b,148,0.98,'late damage arrives','right',c.orange,13);
words(b,148,0.86,'like a tracer','right',c.orange,13);
words(b,148,0.66,'the agent''s weight falls','right',c.blue,13);
words(b,148,0.54,'like a reactant','right',c.blue,13);
dark = [0.32 0.32 0.32];
words(a,x,2.02,'Share of the damage that the agent counts','left',dark,12);
words(a,x,1.50,'= unconverted part of a first-order reactant','left',dark,12);
words(a,x,0.82,sprintf('only %.0f%% for this catalyst',100/(1 + life/look)),'left',c.blue,13.5);
end

function tracer(f,a,x,r)
% Shares of all tracer curves between a stirred tank and plug flow.
c = ld_colors();
heading(a,x,'A tracer test gives the share',sprintf('%d measured curves',r.curves));
b = axes('Parent',f,'Units','centimeters','Position',[x+1.25 3.85 6.25 4.45]);  hold(b,'on');
D = 10.^(-1:0.02:1.2);
plot(b,D,1./(1 + D),'-','Color',c.gray,'LineWidth',2.6);
plot(b,D,exp(-D),'-','Color',c.black,'LineWidth',2.6);
name = {'fluidized bed','plate','tube','tanks'};  tone = {c.blue,c.orange,c.green,c.purple};  mark = {'o','s','^','d'};
for i = 1:4
    k = strncmp(r.vessel,name{i},numel(name{i}));  D = r.Da*10^(0.055*(i - 2.5));
    for j = 1:numel(r.Da), plot(b,D(j)*[1 1],[min(r.share(j,k)) max(r.share(j,k))],'-','Color',tone{i},'LineWidth',2.6); end
    plot(b,D,median(r.share(:,k),2)',mark{i},'MarkerSize',6.5,'MarkerFaceColor',tone{i},'MarkerEdgeColor','w','LineWidth',0.5);
end
set(b,'XScale','log','XLim',[0.15 13],'YLim',[0 1],'XTick',[0.25 0.5 1 2 4 8],'XTickLabel',{'0.25','0.5','1','2','4','8'}, ...
    'XMinorTick','off','YTick',[0 0.5 1]);
style(b,'residence time / look-ahead time','share counted');
words(b,12.5,0.93,'stirred tank','right',c.gray,13);
words(b,0.17,0.10,'plug flow','left',c.black,13);
words(a,x,2.02,'fluidized bed','left',c.blue,12.5);     words(a,x+4.0,2.02,'plate reactor','left',c.orange,12.5);
words(a,x,1.42,'coiled tube','left',c.green,12.5);        words(a,x+4.0,1.42,'cascade of tanks','left',c.purple,12.5);
words(a,x,0.82,'For damage carried by a material','left',[0.32 0.32 0.32],12);
end

function reactor(f,a,x,r)
% Weekly profit of the reactor.
c = ld_colors();
heading(a,x,'A steady-state price repairs it',sprintf('simulated reactor, %d agents each',r.trained.usual.agents));
b = axes('Parent',f,'Units','centimeters','Position',[x+1.05 3.85 6.65 4.45]);  hold(b,'on');
w = (1:156) - 0.5;
plot(b,w,r.weekly.usual.profit(2,:),'-','Color',c.orange,'LineWidth',2.6);
plot(b,w,r.weekly.charged.profit(2,:),'-','Color',c.blue,'LineWidth',2.6);
set(b,'XLim',[0 156],'YLim',[0 68],'XTick',0:52:156,'YTick',0:20:60);
style(b,'week','profit (1000 USD/d)');
words(b,153,62,'with the charge','right',c.blue,13);
words(b,153,34,'usual training','right',c.orange,13);
dark = [0.32 0.32 0.32];
words(a,x,2.02,'Multipliers of the steady-state optimizer','left',dark,12);
words(a,x,1.50,'are the prices of the slow states.','left',dark,12);
words(a,x,0.82,sprintf('%.1f%% of the best profit, not %.0f%%',100*r.trained.charged.part,100*r.trained.usual.part),'left',c.blue,13.5);
end

function style(b,x,y)
k = [0.15 0.15 0.15];
set(b,'TickDir','out','XColor',k,'YColor',k,'Color','w','TickLength',[0.012 0.012],'Box','off','Layer','top','FontSize',11.5);
xlabel(b,x,'FontSize',12.5,'Color',[0.1 0.1 0.1]);
ylabel(b,y,'FontSize',12.5,'Color',[0.1 0.1 0.1]);
end

function heading(a,x,name,below)
text(x,9.52,name,'Parent',a,'FontSize',15.5,'FontWeight','bold','VerticalAlignment','baseline');
words(a,x,9.00,below,'left',[0.32 0.32 0.32],11.5);
end

function words(a,x,y,s,align,colour,points)
% Text centred at the height y.
text(x,y,s,'Parent',a,'FontSize',points,'Color',colour,'HorizontalAlignment',align,'VerticalAlignment','middle');
end
