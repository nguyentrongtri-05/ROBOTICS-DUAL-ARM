function ok = spawnSample(app, quiet)
% SPAWNSAMPLE  Cap 1 phoi mau moi vao dau bang tai (OT#5 cua TU 1: suon len = 1 phoi, giu ON = cap
%   tu dong theo nhip S.prod.feedPeriod - xem stepWorld). Phoi da roi / nam tu do tren ban duoc don di.
%   Khong cap neu dau bang tai dang co phoi hoac da du S.maxSamples phoi tren day chuyen.
%   quiet = true: khong bao trang thai khi khong cap duoc (bo cap tu dong thu lai moi nhip).
    if nargin < 2, quiet = false; end
    ok = false;
    keep = ~ismember({app.S.smp.state}, {'none', 'fallen', 'free'});
    app.S.smp = app.S.smp(keep);
    p0 = [app.S.convX, app.S.convFeedY, 0.021];
    for k = 1:numel(app.S.smp)
        s = app.S.smp(k);
        if strcmp(s.state, 'conv') && s.pos(2) < p0(2) + 0.045
            if ~quiet
                showStatus(app, '[CAP PHOI] Dau bang tai dang co phoi - khong cap them.', 'ok');
            end
            return;
        end
    end
    if numel(app.S.smp) >= app.S.maxSamples
        if ~quiet
            showStatus(app, sprintf('[CAP PHOI] Da co %d phoi tren day chuyen - khong cap them.', app.S.maxSamples), 'warn');
        end
        return;
    end
    no = app.S.sampleNo + 1;
    app.S.sampleNo = no;
    good = ~app.S.nextNG && mod(no, app.S.prod.ngEvery) ~= 0;
    app.S.nextNG = false;
    app.S.smp(end+1) = newSample(p0, no, good, 'conv');
    app.S.lotFed = app.S.lotFed + 1;
    ok = true;
end
