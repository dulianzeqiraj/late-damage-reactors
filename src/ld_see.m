function x = ld_see(a,s)
% Inputs of the agent, brought to a similar size.
%   simple stores  hour, load that is wanted and, if it is measured, the content of the stores
%   cracking unit  hour, air temperature and, without a charge, the metal; also the residue
%                  fraction of the hour before if a change of it has a cost
%   reactor        feed and activity of the catalyst
switch a.kind
    case 'cracker'
        x = [sin(2*pi*s.hour/24); cos(2*pi*s.hour/24); s.air/4];
        if ~a.charged, x = [x; (s.metal - 2300)/600]; end
        if a.turn > 0, x = [x; (s.last - 16)/6]; end
    case 'reactor'
        x = [s.feed; (s.active - 0.5)/0.25];
    otherwise
        x = [sin(2*pi*s.hour/24); cos(2*pi*s.hour/24); s.e/0.09];
        if a.seen, x = [x; (s.store - 0.8)/0.2]; end
end
end
