function ld_run_survey()
% Section 6.6: look-ahead times of published agents for process plants, and what the same settings
% would mean for a catalyst that is exchanged slowly.
% Input:  data/published_settings.csv, results/steady.json, results/cracker.json
% Output: results/survey.json
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
f = fopen(fullfile(here,'data','published_settings.csv'),'r');  fgetl(f);
t = textscan(f,'%s%s%s%f%f%s','Delimiter',',');  fclose(f);
r.study = t{1}';  r.task = t{2}';  r.group = t{3}';  r.discount = t{4}';  r.step = t{5}';
r.look = -r.step./log(r.discount);                              % days
r.studies = numel(unique(r.study));  r.settings = numel(r.study);
s = ld_load(fullfile(here,'results'),'steady');
c = ld_load(fullfile(here,'results'),'cracker');
r.cracker = ld_share('store',c.unit.T,r.look);                  % share of the metals on the cracking catalyst
r.reactor = ld_share('store',s.best.life,r.look);               % and of the activity of the reactor at its best state
v = ld_reactor_steady(ld_reactor(1,0),r.look);                  % steady state of the reactor with the same look-ahead time
r.T = v.T;  r.w = v.w;  r.profit = v.profit/s.best.profit;
t = logspace(-4,3.2,73);  v = ld_reactor_steady(ld_reactor(1,0),t);
r.curve = struct('look',t,'profit',v.profit/s.best.profit);
r.median = median(r.look);  r.low = min(r.look);  r.high = max(r.look);
r.few = sum(r.reactor < 0.1);                                   % settings that count less than a tenth of it
ld_save(fullfile(here,'results'),'survey',r);
end
