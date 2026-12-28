function [r,curve] = ld_tracer(folder)
% Measured tracer curves of small reactors (folder data): mean time, spread and share.
%   steps   one light beam passes the inlet and the outlet. The first rise of the signal is
%           the step at the inlet, the second one the answer at the outlet.
%   pulses  salt is injected at the time 0 and its conductivity measured at the outlet, three
%           repeats in the columns k1 to k3
% Fields, one column for each curve: kind of vessel, mean time (s), spread (variance divided by
% the square of the mean), share for the ratios Da of mean time to look-ahead time. The cell
% curve holds the times (s) and the part of the tracer that has left.
r = struct('Da',[0.25 0.5 1 2 4 8],'vessel',{{}},'mean',[],'spread',[],'share',[],'test',[]);
curve = {};
[number,vessel] = list(fullfile(folder,'tracer_steps_list.csv'));
x = dlmread(fullfile(folder,'tracer_steps.csv'),',',1,0);
for i = 1:numel(number)
    k = x(:,1) == number(i);
    [t,in,out] = split(x(k,2)',x(k,3)');
    if ~isempty(t), r = add(r,vessel{i},i,t,in,out);  curve{end+1} = [t; out]; end
end
[number,vessel] = list(fullfile(folder,'tracer_pulses_list.csv'));  %#ok<ASGLU>
x = dlmread(fullfile(folder,'tracer_pulses.csv'),',',1,0);
for i = 1:numel(number)
    k = x(:,1) == number(i);  t = x(k,2)';
    for j = 1:3
        y = x(k,2+j)';  y = y - mean(y(1:3));       % conductivity of the water before the salt arrives
        if y(end) > 0.05*max(y), continue, end      % the end of the curve is missing
        F = [0 cumsum((y(1:end-1) + y(2:end))/2.*diff(t))];
        r = add(r,'fluidized bed',i,t,ones(size(t)),F/F(end));  curve{end+1} = [t; F/F(end)];
    end
end
end

function r = add(r,vessel,test,t,in,out)
% Moments and shares from the two signals, both 0 at the start and 1 at the end.
between = @(y) sum((y(1:end-1) + y(2:end))/2.*diff(t));
m = between(in - out);
v = 2*between(t.*(in - out)) - 2*between(1 - in)*m - m^2;                        % variance added by the vessel
n = numel(r.mean) + 1;
r.vessel{n} = vessel;  r.test(n) = test;  r.mean(n) = m;  r.spread(n) = v/m^2;
for i = 1:numel(r.Da)
    s = r.Da(i)/m;  e = exp(-s*t);
    last = e(end)/s;                                % both signals stay at 1 afterwards
    r.share(i,n) = (between(out.*e) + last)/(between(in.*e) + last);
end
end

function [t,in,out] = split(t,y)
% Signals at the inlet and at the outlet from the sum of both. Empty if the record has a gap.
n = numel(y);  start = find(y > 0.15*median(y(round(0.7*n):n)),1);
y = y - median(y(1:max(1,start - 3)));
high = median(y(round(0.7*n):n));  step = y(min(n,start + 8));  last = n;
for i = 1:6                                         % heights of the two rises, from the time between them
    half = start + find(y(start+1:end) > (step + high)/2,1);
    k = start + (ceil(0.15*(half - start)):floor(0.4*(half - start)));
    step = median(y(k));
    last = min(n,start + round(4.5*(half - start)));  % the later part of the record is not needed
    high = median(y(last - round(0.2*(last - start)):last));
end
in = min(max(y/step,0),1);  in(k(1):end) = 1;  in(1:start-1) = 0;
out = min(max((y - step)/(high - step),0),1);  out(1:k(end)) = 0;
k = max(1,start - 1):last;  t = t(k) - t(k(1));  in = in(k);  out = out(k);  out(end) = 1;
if max(diff(t)) > 5*median(diff(t)), t = []; end
end

function [number,vessel] = list(file)
% First two columns of a list of tests.
f = fopen(file);  fgetl(f);  c = textscan(f,'%f %s %*[^\n]','Delimiter',',');  fclose(f);
number = c{1};  vessel = c{2};
end
