function [profit,ageing,yield] = ld_reactor_rates(a,T,w,active,feed)
% Profit of the reactor (1000 USD per day), rate constant of the ageing (1/d) and yields of
% product and by-product.
%   T       temperature, deg C         w     fresh catalyst, t/d
%   active  activity of the catalyst   feed  feed divided by its mean
% The fields of a may be rows with one value for each column of T.
f = 1000/8.314462618*(1/(a.middle_T + 273.15) - 1./(T + 273.15));
one = a.fast.*exp(a.energy(1,:).*f).*active./feed;  % A -> B on the catalyst
two = a.side.*exp(a.energy(2,:).*f)./feed;          % A -> C
ageing = a.decay.*exp(a.energy(3,:).*f);
rest = 1 + one + two;
profit = a.feed.*feed.*(a.gain.*one - a.loss.*two)./rest - a.fresh(1,:).*w - a.fresh(2,:).*w.^2;
if nargout > 2, yield = [one./rest; two./rest]; end
end
