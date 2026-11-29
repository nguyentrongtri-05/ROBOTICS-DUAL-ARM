function [mn, mx] = sampleBox(app)
% SAMPLEBOX  Hop bao (moi hang 1 phoi) cua cac phoi mau dang nam yen (khong bi hut).
    mn = zeros(0, 3);
    mx = zeros(0, 3);
    for k = 1:numel(app.S.smp)
        s = app.S.smp(k);
        c = s.pos;
        switch s.state
            case 'fallen'
                mn(end+1, :) = [c(1:2) - 0.024, c(3) - 0.018]; %#ok<AGROW>
                mx(end+1, :) = [c(1:2) + 0.024, c(3) + 0.018]; %#ok<AGROW>
            case {'conv1', 'conv2', 'rotary', 'free'}
                mn(end+1, :) = [c(1:2) - 0.018, c(3) - 0.018]; %#ok<AGROW>
                mx(end+1, :) = [c(1:2) + 0.018, c(3) + 0.028]; %#ok<AGROW>
        end
    end
end
