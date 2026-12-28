function s = ld_reactor_local(a,T,w,active,worth)
% Conditions of Theorem 2(c) at steady states of the reactor, from exact derivatives of a step of one hour.
% The change of the activity in a step follows from its rate at the start of the step.
%   worth   price of the activity in the charge
% The cost of a step with the charge is L = -a.hour*(profit + worth*(change of the activity per day)).
% A decision at its limit is left out if L pushes it against the limit.
%   number  Eq. (20)
%   convex  second derivatives of L with respect to the free decisions are positive definite
%   strict  the steady state is a strict minimum of L among the steady states next to it
%   slope   distance of the free decisions to the zero of the slope of L, deg C and t/d
%   held    decisions at a limit are pushed against it by the slope of L
% The fields of a may be rows with one value for each column of T.
K = T + 273.15;  c = 1000/8.314462618;
one = a.fast.*active.*exp(c*a.energy(1,:).*(1/(a.middle_T + 273.15) - 1./K));    % A -> B
two = a.side.*exp(c*a.energy(2,:).*(1/(a.middle_T + 273.15) - 1./K));            % A -> C
age = a.decay.*exp(c*a.energy(3,:).*(1/(a.middle_T + 273.15) - 1./K));           % ageing, 1/d
[one_T,one_TT] = slopes(one,a.energy(1,:),c,K);
[two_T,two_TT] = slopes(two,a.energy(2,:),c,K);
[age_T,age_TT] = slopes(age,a.energy(3,:),c,K);
D = 1 + one + two;  Y = (a.gain.*one - a.loss.*two)./D;                          % margin per tonne of feed
Y_T = (a.gain.*one_T - a.loss.*two_T - Y.*(one_T + two_T))./D;
Y_a = (a.gain - Y).*one./active./D;
Y_TT = (a.gain.*one_TT - a.loss.*two_TT - Y.*(one_TT + two_TT) - 2*Y_T.*(one_T + two_T))./D;
Y_Ta = ((a.gain - Y).*one_T./active - Y_T.*one./active - Y_a.*(one_T + two_T))./D;
Y_aa = -2*Y_a.*one./active./D;
h = a.hour;  c1 = a.fresh(2,:);
f_a = 1 - h*(w./a.stock + age);  f_T = -h*active.*age_T;  f_w = h*(1 - active)./a.stock;
L_T = -h*(a.feed*Y_T - worth.*active.*age_T);
L_w = h*(a.fresh(1,:) + 2*c1.*w - worth.*(1 - active)./a.stock);
L_TT = -h*(a.feed*Y_TT - worth.*active.*age_TT);  L_ww = 2*h*c1;                 % the mixed derivative is zero
L_Ta = -h*(a.feed*Y_Ta - worth.*age_T);  L_wa = h*worth./a.stock;  L_aa = -h*a.feed*Y_aa;
side_T = (T > a.range_T(2) - 0.01) - (T < a.range_T(1) + 0.01);                  % 1 at the upper limit, -1 at the lower one
side_w = (w > a.range_w(2) - 1e-6) - (w < a.range_w(1) + 1e-6);
free_T = side_T == 0;  free_w = side_w == 0;
s.number = f_a - free_T.*f_T.*L_Ta./L_TT - free_w.*f_w.*L_wa./L_ww;
s.convex = (L_TT > 0 | ~free_T) & (L_ww > 0 | ~free_w);
g_T = f_T./(1 - f_a);  g_w = f_w./(1 - f_a);                                     % steady change of the activity with the decisions
M_T = L_TT + 2*g_T.*L_Ta + g_T.^2.*L_aa;  M_w = L_ww + 2*g_w.*L_wa + g_w.^2.*L_aa;
M_x = g_T.*L_wa + g_w.*L_Ta + g_T.*g_w.*L_aa;
s.strict = (M_T > 0 | ~free_T) & (M_w > 0 | ~free_w) & (M_T.*M_w > M_x.^2 | ~(free_T & free_w));
s.slope = [free_T.*L_T./L_TT; free_w.*L_w./L_ww];
s.held = (side_T.*L_T < 0 | free_T) & (side_w.*L_w < 0 | free_w);
s.free = free_T + free_w;
end

function [d,dd] = slopes(k,energy,c,K)
% First and second derivative of a rate constant with respect to the temperature.
e = c*energy./K.^2;
d = k.*e;  dd = k.*(e.^2 - 2*e./K);
end
