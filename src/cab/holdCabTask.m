function holdCabTask(app, cab, why)
% HOLDCABTASK  Dung job dang chay nen cua tu dieu khien cab (HOLD, alarm, E-STOP, PAUSE).
%   Lenh cho dang do bi huy (PULSE: tat ngo ra), truc duoc giai phong; START chay lai tu dong do.
    idx = cabTaskIdx(app, cab);
    if idx == 0, return; end
    t = app.S.tasks{idx};
    if ~strcmp(t.state, 'run'), return; end
    if ~isempty(t.op)
        if isfield(t.op, 'offOut') && t.op.offOut > 0
            prevCab = app.S.curCab;
            app.S.curCab = cab;
            setOutput(app, t.op.offOut, false);
            app.S.curCab = prevCab;
            t.ctx.pc = t.opNextPc;
        end
        t.op = [];
    end
    app.S.axisOwner(app.S.axisOwner == t.slot) = -1;
    t.state = 'hold';
    app.S.tasks{idx} = t;
    if nargin >= 3 && ~isempty(why)
        showStatus(app, sprintf('[TU %d %s] JOB %s dung - nhan START tren pendant TU %d de chay tiep.', ...
            cab, why, t.job, cab), 'warn');
        logEvent(app, sprintf('TU %d: %s - job %s dung', cab, why, t.job));
    end
    updateTaskLabel(app);
end
