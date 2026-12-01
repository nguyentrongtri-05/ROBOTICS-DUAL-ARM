function ok = spawnSample(app, lane)
% SPAWNSAMPLE  Cap 1 phoi mau moi vao dau Bang tai <lane> (1: xung OT#5 cua TU 1, 2: xung OT#8 cua TU 2).
%   Phoi da roi / nam tu do tren ban duoc don di. Khong cap neu dau bang tai
%   dang co phoi hoac da du S.maxSamples phoi tren day chuyen.
    if nargin < 2, lane = 1; end
    ok = false;
    keep = ~ismember({app.S.smp.state}, {'none', 'fallen', 'free'});
    app.S.smp = app.S.smp(keep);
    if lane == 2
        p0 = [app.S.conv2FeedX, 0.26, 0.021];
        ax = 1;
    else
        p0 = [0.22, app.S.conv1FeedY, 0.021];
        ax = 2;
    end
    st = sprintf('conv%d', lane);
    for k = 1:numel(app.S.smp)
        s = app.S.smp(k);
        if strcmp(s.state, st) && s.pos(ax) < p0(ax) + 0.045
            showStatus(app, sprintf('[CAP PHOI] Dau Bang tai %d da co phoi - khong cap them.', lane), 'ok');
            return;
        end
    end
    if numel(app.S.smp) >= app.S.maxSamples
        showStatus(app, sprintf('[CAP PHOI] Da co %d phoi tren day chuyen - khong cap them.', app.S.maxSamples), 'warn');
        return;
    end
    no = app.S.sampleNo + 1;
    app.S.sampleNo = no;
    good = ~app.S.nextNG && mod(no, app.S.ngEvery) ~= 0;
    app.S.nextNG = false;
    app.S.smp(end+1) = newSample(p0, no, good, st);
    ok = true;
end
