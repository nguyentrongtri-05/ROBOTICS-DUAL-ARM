function R = newRacks()
% NEWRACKS  2 khay mau rong o vi tri goc. Moi khay: name, home ('fill' | 'station'),
%   state (fill | station | r1_grip | r2_grip | drawer | inside | free), T (tu the), gripT, slots (1x6).
    R = struct('name', {'A', 'B'}, 'home', {'fill', 'station'}, 'state', {'fill', 'station'}, ...
        'T', {rackPoseAt('fill', 0), rackPoseAt('station', 0)}, 'gripT', {eye(4), eye(4)}, ...
        'slots', {false(1, 6), false(1, 6)});
end
