function R = newRacks()
% NEWRACKS  4 khay mau rong o vi tri goc: A1 tai tram xep 1, A2 tai cua ra 1 (phia R1),
%   B1 tai tram xep 2, B2 tai cua ra 2 (phia R2).
%   Moi khay: name, side (1 / 2), state (fill | out | drawer | inside | r1_grip | r2_grip | free),
%   st (chi so tram trong rackGeom().st, 0 khi dang hut / tu do), T (tu the), gripT, slots (1x6).
    keys = {'F1', 'M1', 'F2', 'M2'};
    kinds = {'fill', 'out', 'fill', 'out'};
    st = cellfun(@rackStation, keys, 'UniformOutput', false);
    T = cellfun(@(k) rackPoseAt(k, 0), st, 'UniformOutput', false);
    R = struct('name', {'A1', 'A2', 'B1', 'B2'}, 'side', {1, 1, 2, 2}, 'state', kinds, 'st', st, ...
        'T', T, 'gripT', {eye(4), eye(4), eye(4), eye(4)}, 'slots', {false(1, 6), false(1, 6), false(1, 6), false(1, 6)});
end
