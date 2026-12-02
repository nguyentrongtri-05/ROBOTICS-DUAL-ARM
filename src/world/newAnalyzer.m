function an = newAnalyzer()
% NEWANALYZER  Trang thai 2 dau vao May phan tich (an(1) = dau vao 1 phia R1, an(2) = dau vao 2 phia R2).
%   state: open | closing | running | opening; pos 0 = ngan keo ra, 1 = vao trong may; nDone = so mau da phan tich.
    an = struct('state', {'open', 'open'}, 'pos', {0, 0}, 't', {0, 0}, 'nDone', {0, 0});
end
