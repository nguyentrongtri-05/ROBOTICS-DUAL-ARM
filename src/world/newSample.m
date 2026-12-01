function s = newSample(pos, no, good, state)
% NEWSAMPLE  Tao 1 phoi mau (phan tu cua S.smp) nam tren Bang tai 1 (mac dinh) hoac state cho truoc.
    if nargin < 4, state = 'conv1'; end
    s = struct('pos', pos, 'state', state, 'good', good, 'scanned', false, 'no', no, 'grip', [0 0 0.028]);
end
