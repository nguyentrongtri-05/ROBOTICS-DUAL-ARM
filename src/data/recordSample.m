function recordSample(app)
    if ~app.S.recOn || ~(app.S.running || app.S.busy || cabRunning(app, 0)), return; end
    if app.S.rec.n >= size(app.S.rec.data, 1)
        if app.S.rec.n >= 300000, return; end
        app.S.rec.data = [app.S.rec.data; nan(10000, app.S.rec.nCols)];
    end
    [~, T1] = fkR(app, 1, app.S.qDeg(1, :));
    [~, T2] = fkR(app, 2, app.S.qDeg(2, :));
    ins = zeros(1, 8);
    for n = 1:8
        ins(n) = getInput(app, n);
    end
    lineNo = -1;
    if ~isempty(app.S.ctx) && app.S.ctx.isMain
        lineNo = app.S.ctx.pc - 1;
    end
    app.S.rec.n = app.S.rec.n + 1;
    app.S.rec.data(app.S.rec.n, :) = [app.S.simTime, lineNo, app.S.activeRobot, app.S.qDeg(1, :), app.S.qDeg(2, :), ...
        T1(1:3, 4)' * 1000, T2(1:3, 4)' * 1000, nnz([app.S.racks.slots]), double(app.S.out), ins, newestSamplePos(app) * 1000, ...
        getInput(app, 9)];
end

function p = newestSamplePos(app)
    % Vi tri phoi mau cap gan nhat (NaN neu khong co phoi tren day chuyen)
    p = nan(1, 3);
    if ~isempty(app.S.smp)
        [~, k] = max([app.S.smp.no]);
        p = app.S.smp(k).pos;
    end
end
