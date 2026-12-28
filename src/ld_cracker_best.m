function b = ld_cracker_best(a,s)
% Residue fraction (%) with the best margin of the hour. The air blower of the
% regenerator delivers less air in warm hours, so that less residue can be burned off.
b = a.best - a.warm*(a.day*sin(2*pi*(s.hour - 9)/24) + s.air);
end
