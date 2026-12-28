function ld_print(f,folder,name)
% Writes the figure as PNG with 600 dots per inch and closes it.
if ~exist(folder,'dir'), mkdir(folder); end
ld_symbols(f);
print(f,'-dpng','-r600',fullfile(folder,[name '.png']));
close(f);
end
