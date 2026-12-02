function s = newSample(pos, no, good, state)
% NEWSAMPLE  Tao 1 phoi mau (phan tu cua S.smp) nam tren bang tai (mac dinh) hoac state cho truoc.
    if nargin < 4, state = 'conv'; end
    s = struct('pos', pos, 'state', state, 'good', good, 'scanned', false, 'no', no, 'grip', [0 0 0.028]);
end
