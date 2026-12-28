function f = ld_share(kind,theta,Tg,extra)
% Share of the late damage that an agent with look-ahead time Tg counts after long
% training (Table 1). It equals the part of a reactant that leaves the
% same vessel unconverted if the reactant decays with the rate constant 1/Tg.
%   theta  mean arrival time, or the time named below, in the unit of Tg
switch kind
    case 'delay',  f = exp(-theta./Tg);                                 % plug flow
    case 'store',  f = 1./(1 + theta./Tg);                              % stirred tank
    case 'stores', f = (1 + theta./(extra.*Tg)).^(-extra);              % extra = number of tanks in series
    case 'dispersion'                                                   % closed vessel, extra = Peclet number (Wehner and Wilhelm, 1956)
        q = sqrt(1 + 4*theta./(extra.*Tg));
        f = 4*q.*exp(extra.*(1 - q)/2)./((1 + q).^2 - (1 - q).^2.*exp(-extra.*q));
    case 'loop',   f = 1./(1 + theta./(extra.*Tg));                     % theta = time of a pass, extra = part that leaves with each pass
    case 'run',    f = Tg./theta.*(1 - exp(-theta./Tg));                % constant damage for the time theta
    case 'most'                                                         % largest share for a mean time and extra = variance/mean^2
        f = extra./(1 + extra) + exp(-(1 + extra).*theta./Tg)./(1 + extra);
end
end
