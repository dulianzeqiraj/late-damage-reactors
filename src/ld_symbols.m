function ld_symbols(f)
% Replaces the circles, squares, triangles and diamonds of a figure by filled
% areas of the same size, which keep a clean outline in print.
list = findobj(f,'Type','axes');
for i = 1:numel(list)
    a = list(i);  kids = get(a,'Children');  new = [];
    for j = 1:numel(kids)
        h = kids(j);
        if strcmp(get(h,'Type'),'line') && any(strcmp(get(h,'Marker'),{'o','s','square','^','v','d','diamond'}))
            new = [new; areas(a,h)];                    % the topmost object comes first
            if strcmp(get(h,'LineStyle'),'none')
                delete(h);  continue
            end
            set(h,'Marker','none');
        end
        new = [new; h];
    end
    set(a,'Children',new);
end
end

function out = areas(a,h)
% Two areas for each symbol: the face and, below it, the edge.
[s,c,rho] = outline(get(h,'Marker'));
r = get(h,'MarkerSize')/2;  e = get(h,'LineWidth')/2;   % points
face = colour(get(h,'MarkerFaceColor'),h);  edge = colour(get(h,'MarkerEdgeColor'),h);
x = get(h,'XData');  y = get(h,'YData');  out = [];
p = get(a,'Position')*72/2.54;                          % axes in points
for k = numel(x):-1:1
    u = place(x(k),get(a,'XLim'),get(a,'XScale'),p(3));
    v = place(y(k),get(a,'YLim'),get(a,'YScale'),p(4));
    pair = [];
    for g = [-1 1]                                      % face, edge
        q = r*(c + (s - c)*(1 + g*e/(rho*r)));
        tone = edge;
        if g < 0, tone = face; end
        X = value(u + q(1,:),get(a,'XLim'),get(a,'XScale'),p(3));
        Y = value(v + q(2,:),get(a,'YLim'),get(a,'YScale'),p(4));
        pair = [pair; patch('XData',X,'YData',Y,'Parent',a,'FaceColor',tone,'EdgeColor','none','Clipping','off')];
    end
    out = [out; pair];
end
end

function [s,c,rho] = outline(m)
% Corners for the half size one, centre and radius of the inscribed circle.
c = [0; 0];  rho = 1;
switch m
    case 'o',              w = 2*pi*(0:59)/60;  s = [cos(w); sin(w)];
    case {'s','square'},   s = [-1 1 1 -1; -1 -1 1 1];
    case {'d','diamond'},  s = [0 1 0 -1; -1 0 1 0];  rho = sqrt(0.5);
    otherwise
        rho = 2/(1 + sqrt(5));  s = [-1 1 0; -1 -1 1];  c = [0; rho - 1];
        if m == 'v', s(2,:) = -s(2,:);  c = -c; end
end
c = c*ones(1,size(s,2));
end

function t = colour(t,h)
% Colour of a marker: 'auto' is the colour of its line, 'none' the white of the paper.
if ischar(t)
    if strcmp(t,'auto'), t = get(h,'Color'); elseif strcmp(t,'none'), t = [1 1 1]; end
end
end

function u = place(x,L,kind,len)
% Distance of x from the lower end of an axis of the length len.
if strcmp(kind,'log'), u = log(x/L(1))/log(L(2)/L(1)); else, u = (x - L(1))/(L(2) - L(1)); end
u = u*len;
end

function x = value(u,L,kind,len)
% The way back: from the distance u to the units of the axis.
u = u/len;
if strcmp(kind,'log'), x = L(1)*exp(u*log(L(2)/L(1))); else, x = L(1) + u*(L(2) - L(1)); end
end
