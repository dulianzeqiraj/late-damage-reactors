function s = ld_load(folder,name)
% Results written by ld_save.
s = jsondecode(fileread(fullfile(folder,[name '.json'])));
end
