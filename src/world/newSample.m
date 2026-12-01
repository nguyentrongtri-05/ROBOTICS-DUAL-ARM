function s = newSample(pos, no, good)
% NEWSAMPLE  Tao 1 phoi mau (phan tu cua S.smp) nam tren Bang tai 1.
    s = struct('pos', pos, 'state', 'conv1', 'good', good, 'scanned', false, 'no', no, 'grip', [0 0 0.028]);
end
