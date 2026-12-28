function ld_run_all()
% Repeats all results and figures of the article. Agents already in the folder work are not
% trained again.
here = fileparts(mfilename('fullpath'));
addpath(here);  addpath(fullfile(here,'src'));
ld_run_theory();
ld_run_tracer();
ld_run_steady();
ld_work('store',1,1);    ld_run_store();
ld_work('cracker',1,1);  ld_run_cracker();
ld_work('reactor',1,1);  ld_run_reactor();
ld_run_survey();
ld_run_text();
for i = 1:10, feval(sprintf('ld_figure%d',i)); end
ld_graphical_abstract();
end
