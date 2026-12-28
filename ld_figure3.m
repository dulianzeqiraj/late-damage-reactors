function ld_figure3()
% Figure 3. Procedure: from the residence times and the steady-state optimizer to an agent
% that counts the slow states.
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
size_cm = [18.2 14.4];  f = ld_sheet(size_cm(1),size_cm(2));
a = axes('Parent',f,'Units','centimeters','Position',[0 0 size_cm],'XLim',[0 size_cm(1)],'YLim',[0 size_cm(2)],'Visible','off');
hold(a,'on');
c = ld_colors();  dark = [0.35 0.35 0.35];  pale = @(k) 1 - 0.16*(1 - k);
x = 0.4;  w = 10.4;  m = x + w/2;
ld_box(a,[x 12.55 w 1.6],{'List the slow states that the decisions change:','catalyst, deposits, impurities in a loop.','Find their mean residence time.'},pale(c.blue),c.blue);
ld_arrow(a,[m m],[12.55 11.95]);
ld_box(a,[x 10.65 w 1.3],{'Divide it by the look-ahead time of the agent.','For a material, a tracer curve gives \phi directly.'},pale(c.blue),c.blue);
ld_arrow(a,[m m],[10.65 10.05]);
ld_question(a,[x + 1.3 7.95 w - 2.6 2.1],{'Does the agent count','more than 95%?'},[1 0.97 0.86],c.yellow);
ld_arrow(a,[x + w - 1.3, 13.0],[9.0 9.0]);
text(11.4,9.29,'yes','Parent',a,'HorizontalAlignment','center','VerticalAlignment','middle');
ld_box(a,[13.0 8.25 4.8 1.5],{'Train the agent','in the usual way.'},[0.96 0.96 0.96],dark);
ld_arrow(a,[m m],[7.95 7.25]);
text(m + 0.38,7.62,'no','Parent',a,'HorizontalAlignment','center','VerticalAlignment','middle');
ld_box(a,[x 5.95 w 1.3],{'Optimize the steady state of the process model.','Its multipliers are the prices {\bf\itp} of the slow states.'},pale(c.orange),c.orange);
ld_arrow(a,[m m],[5.95 5.35]);
ld_question(a,[x + 1.3 3.25 w - 2.6 2.1],{'Is the return to this','state assured?'},[1 0.97 0.86],c.yellow);
ld_arrow(a,[x + w - 1.3, 13.0],[4.30 4.30]);
text(11.4,4.59,'no','Parent',a,'HorizontalAlignment','center','VerticalAlignment','middle');
ld_box(a,[13.0 3.35 4.8 1.9],{'Keep a predictive','controller for the','slow states.'},[0.96 0.96 0.96],dark);
ld_arrow(a,[m m],[3.25 2.55]);
text(m + 0.42,2.92,'yes','Parent',a,'HorizontalAlignment','center','VerticalAlignment','middle');
ld_box(a,[x 1.25 w 1.3],{'Train the agent. Every cost includes {\bf\itp} times','the change of the slow states in this step.'},pale(c.green),c.green);
ld_arrow(a,[m m],[1.25 0.75]);
ld_box(a,[x 0.05 w 0.7],{'Test it. Count the slow states that are left at the end.'},pale(c.green),c.green);
ld_box(a,[13.0 0.05 4.8 1.5],{'New optimum?','Pass on the new price.'},pale(c.orange),c.orange);
ld_arrow(a,[x + w, 13.0],[0.40 0.40]);
ld_arrow(a,[17.8 18.05 18.05 x + w],[0.8 0.8 6.6 6.6]);
ld_print(f,fullfile(here,'figures'),'Figure_3');
end
