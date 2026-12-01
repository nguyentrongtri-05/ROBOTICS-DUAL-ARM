function ok = spawnSample(app)
% SPAWNSAMPLE  Cap 1 phoi mau moi vao dau Bang tai 1 (xung OT#5 / nut cap phoi).
%   Phoi da roi / nam tu do tren ban duoc don di. Khong cap neu dau bang tai
%   dang co phoi hoac da du S.maxSamples phoi tren day chuyen.
    ok = false;
    keep = ~ismember({app.S.smp.state}, {'none', 'fallen', 'free'});
    app.S.smp = app.S.smp(keep);
    p0 = [0.22, app.S.conv1FeedY, 0.021];
    for k = 1:numel(app.S.smp)
        s = app.S.smp(k);
        if strcmp(s.state, 'conv1') && s.pos(2) < p0(2) + 0.045
            showStatus(app, '[CAP PHOI] Dau Bang tai 1 da co phoi - khong cap them.', 'ok');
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
    app.S.smp(end+1) = newSample(p0, no, good);
    ok = true;
end
