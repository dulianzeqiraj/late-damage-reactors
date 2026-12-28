function s = ld_set(s,t)
% Copies every field of the structure t into the structure s.
f = fieldnames(t);
for i = 1:numel(f), s.(f{i}) = t.(f{i}); end
end
