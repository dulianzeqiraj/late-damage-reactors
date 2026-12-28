function s = ld_put(s,r,i)
% Copies the states r into the columns i of the states s.
f = fieldnames(s);
for k = 1:numel(f)
    if ndims(s.(f{k})) == 3
        s.(f{k})(:,:,i) = r.(f{k});
    else
        s.(f{k})(:,i) = r.(f{k});
    end
end
end
