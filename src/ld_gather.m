function r = ld_gather(kind)
% Results of the agents of ld_jobs(kind) in the folder work. Agents that differ
% only in their seed form one set; r has one entry for each set.
here = fileparts(fileparts(mfilename('fullpath')));
jobs = ld_jobs(kind);  rows = {};
switch kind
    case 'store'
        same = {'group','way','T','stores','gamma','updates','expected','long'};
        each = {'share','loss','seconds'};
    case 'cracker'
        same = {'group','way','gamma','updates','charged','hold','expected'};
        each = {'share','metal','lost','cost','counted','seconds'};
        rows = {'share','metal','cost'};                % weekly means, one row for each agent
    case 'reactor'
        same = {'group','way','gamma','updates','charged','hold'};
        each = {'T','w','active','profit','seconds'};
        rows = {'T','w','active','profit'};
end
key = {};  r = {};
for i = 1:numel(jobs)
    s = ld_load(fullfile(here,'work'),[kind '_' jobs(i).name]);
    t = rmfield(jobs(i).take,'seed');
    k = jsonencode({jobs(i).group,jobs(i).way,t,jobs(i).world});
    n = find(strcmp(key,k));
    if isempty(n)
        key{end+1} = k;  n = numel(key);
        for j = 1:numel(same), r{n}.(same{j}) = s.(same{j}); end
        r{n}.agents = 0;
    end
    m = r{n}.agents + 1;  r{n}.agents = m;
    for j = 1:numel(each), r{n}.(each{j})(m) = s.(each{j}); end
    for j = 1:numel(rows), r{n}.weeks.(rows{j})(m,:) = s.weeks.(rows{j})(:)'; end
    if strcmp(kind,'cracker'), r{n}.week(m,:) = s.week(:)'; end
    if strcmp(kind,'reactor'), r{n}.week.T(m,:) = s.week.T(:)';  r{n}.week.w(m,:) = s.week.w(:)'; end
end
r = [r{:}];
end
