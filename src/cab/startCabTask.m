function startCabTask(app)
% STARTCABTASK  START tren pendant tu 2: chay job cua tu do NEN (khong chan giao dien),
%   song song va doc lap voi tu 1. Task kieu 'cab' duoc buoc theo dong ho mo phong:
%   trong vong lap job cua tu 1 (simTick) hoac bang bo dinh thoi khi tu 1 dung (cellTick).
%   Task dang HOLD / PAUSE -> START chay tiep tu dong dang dung.
    cab = app.S.viewCab;
    idx = cabTaskIdx(app, cab);
    if idx > 0
        t = app.S.tasks{idx};
        % Job da bi sua / nap job khac / doi con tro trong luc HOLD -> chay moi tu con tro
        if strcmp(t.state, 'hold') && isequal(t.mainLines, app.S.prog.lines) && ...
                (~t.ctx.isMain || app.S.cursor == t.ctx.pc)
            t.state = 'run';
            app.S.tasks{idx} = t;
            app.S.lastWorldTic = tic;
            showStatus(app, sprintf('[TU %d] START - chay tiep JOB %s.', cab, t.job), 'ok');
            logEvent(app, sprintf('TU %d: START chay tiep job %s', cab, t.job));
            updateAll(app);
            return;
        end
        app.S.tasks(idx) = [];
        app.S.axisOwner(app.S.axisOwner == t.slot) = -1;
    end
    prog = app.S.prog;
    pc = min(max(app.S.cursor, 1), numel(prog.lines));
    [~, frame, shiftOn, shiftVec] = runContextBefore(app, pc);
    t = struct();
    t.slot = cabTaskId(cab);
    t.kind = 'cab';
    t.cab = cab;
    t.job = app.S.jobName;
    t.ctx = struct('prog', prog, 'pc', pc, 'isMain', true);
    t.mainLines = prog.lines;
    t.stack = {};
    t.pendingCall = [];
    t.robot = cab;
    t.frame = frame;
    t.shiftOn = shiftOn;
    t.shiftVec = shiftVec;
    t.op = [];
    t.opNextPc = pc;
    t.state = 'run';
    t.line = '';
    t.label = sprintf('TU %d', cab);
    t.cycleMode = app.S.cycleMode;
    t.cycleStart = app.S.simTime;
    app.S.tasks{end+1} = t;
    app.S.lastWorldTic = tic;
    app.S.cellAccum = 0;
    if isempty(app.S.lastRun) || pc == 1
        app.S.lastRun = newRunRecord(app);
    end
    app.S.lastRun.mode = app.S.mode;
    app.S.lastRun.minOvr = min(app.S.lastRun.minOvr, app.S.ovrPct);
    showStatus(app, sprintf('[TU %d] START JOB %s tu dong %04d (%s, OVR %d%%) - chay song song, doc lap voi TU %d.', ...
        cab, t.job, pc - 1, t.cycleMode, app.S.ovrPct, 3 - cab), 'ok');
    logEvent(app, sprintf('TU %d: START job %s tu dong %04d (%s)', cab, t.job, pc - 1, t.cycleMode));
    updateTaskLabel(app);
    updateAll(app);
end
