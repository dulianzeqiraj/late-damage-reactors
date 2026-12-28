function ld_run_theory()
% Sections 3, 4 and 6.1: every formula against an exact computation.
% Output: results/theory.json
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'src'));
r.updates = ld_check_updates(11);
r.returns = ld_check_returns();
r.loss = ld_check_loss(12);
r.shares = ld_check_shares();
r.bounds = ld_check_bounds();
r.flowsheet = ld_check_flowsheet();
r.inputs = ld_check_inputs();
r.steady = ld_check_steady();
r.hold = ld_check_hold();
r.test = ld_check_test();
t = linspace(0,60,600001);
r.turn.share = [0 0.25 0.5 0.75];
for i = 1:4
    f = r.turn.share(i);
    r.turn.store(i) = ld_turn(1 - exp(-t),t,f);           % one store with a mean time of 1
    r.turn.delay(i) = ld_turn(double(t >= 1),t,f);        % all damage after a time of 1
    r.turn.safe(i) = 2/(1 - f);
end
ld_save(fullfile(here,'results'),'theory',r);
end
