function k = rackStation(kind, side)
% RACKSTATION  Chi so tram khay (trong rackGeom().st) theo loai ('fill' | 'out' | 'drawer') va phia (1 = R1, 2 = R2).
%   rackStation('F1') cung duoc (tra theo key).
    st = rackGeom().st;
    if nargin < 2
        k = find(strcmp({st.key}, kind), 1);
    else
        k = find(strcmp({st.kind}, kind) & [st.side] == side, 1);
    end
end
