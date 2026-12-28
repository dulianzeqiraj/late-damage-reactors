function ld_run_tracer()
% Section 6.2: share of late damage from measured tracer curves of small reactors, against
% simple vessels with the same mean time and spread and against the limits of Theorem 1.
% Output: results/tracer.json
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
[r,curve] = ld_tracer(fullfile(here,'data'));
[X,D] = meshgrid(r.spread,r.Da);
tanks = ld_share('stores',D,1,1./X);                       % as many tanks in series as the spread demands
axial = zeros(size(D));  peclet = zeros(size(r.spread));
for i = 1:numel(r.spread)
    peclet(i) = fzero(@(P) 2/P - 2/P^2*(1 - exp(-P)) - r.spread(i),[1e-2 1e3]);
    axial(:,i) = ld_share('dispersion',r.Da',1,peclet(i));
end
most = ld_share('most',D,1,X);  plug = exp(-D);  tank = 1./(1 + D);
r.curves = numel(r.mean);
r.tests = [max(r.test(~strcmp(r.vessel,'fluidized bed'))) max(r.test(strcmp(r.vessel,'fluidized bed')))];
r.under_plug = sum(sum(r.share < plug));  r.over_tank = sum(sum(r.share > tank));  r.over_most = sum(sum(r.share > most));
r.tanks = [sqrt(mean((tanks - r.share).^2,2)) max(abs(tanks - r.share),[],2)]';       % typical and largest difference, one column for each Da
r.axial = [sqrt(mean((axial - r.share).^2,2)) max(abs(axial - r.share),[],2)]';
r.relative = max(abs(axial./r.share - 1),[],2)';                       % largest relative error of the dispersion formula for each Da
r.plug = max(abs(plug - r.share),[],2)';  r.tank = max(abs(tank - r.share),[],2)';
name = {'fluidized bed','plate','tube','tanks'};
for i = 1:4
    k = strncmp(r.vessel,name{i},numel(name{i}));            % the cascade of tanks was tested at two speeds of its stirrers
    r.kinds(i) = struct('name',name{i},'curves',sum(k),'mean',[min(r.mean(k)) max(r.mean(k))], ...
        'spread',[min(r.spread(k)) median(r.spread(k)) max(r.spread(k))],'share',median(r.share(:,k),2)', ...
        'axial',biggest(axial,r.share,k),'tanks',biggest(tanks,r.share,k),'tank',biggest(tank,r.share,k),'plug',biggest(plug,r.share,k));
end
pick = {'plate','tube','fluidized bed'};                    % three curves for the figure: least, middle and largest spread
for i = 1:3
    k = find(strcmp(r.vessel,pick{i}));  x = r.spread(k);  want = [min(x) median(x) max(x)];
    [~,j] = min(abs(x - want(i)));  k = k(j);  y = curve{k};
    r.sample(i) = struct('name',pick{i},'spread',r.spread(k),'mean',r.mean(k),'time',y(1,:)/r.mean(k),'out',y(2,:));
end
ld_save(fullfile(here,'results'),'tracer',r);
end

function d = biggest(law,share,k)
% Largest difference between a formula and the measured shares of these curves.
d = max(max(abs(law(:,k) - share(:,k))));
end
