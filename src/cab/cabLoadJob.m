function ok = cabLoadJob(app, cab, lines, jobName, jobFile)
% CABLOADJOB  Nap job (cac dong .JBI) vao tu dieu khien cab, du tu do dang hien hay khong.
%   Tu dang hien: nhu setJobLines (co UNDO). Tu kia: chi nap khi job cua tu do khong chay
%   (job dang HOLD / dung vi alarm thi bo, nap job moi).
    ok = false;
    if cab == app.S.viewCab
        app.S.jobFile = jobFile;
        app.S.jobName = jobName;
        setJobLines(app, lines, false);
        ok = true;
        return;
    end
    idx = cabTaskIdx(app, cab);
    if idx > 0
        t = app.S.tasks{idx};
        if strcmp(t.state, 'run')
            return;   % tu kia dang chay -> giu nguyen
        end
        app.S.tasks(idx) = [];
        app.S.axisOwner(app.S.axisOwner == t.slot) = -1;
        updateTaskLabel(app);
    end
    C = app.S.cabStore{cab};
    C.jobLines = cellstr(lines);
    C.jobLines = C.jobLines(:);
    C.jobFile = jobFile;
    C.jobName = jobName;
    C.prog = compileJob(C.jobLines);
    C.cursor = 1;
    C.ctx = [];
    C.stack = {};
    C.pendingCall = [];
    C.undo = {};
    kP = keys(C.prog.posP);
    for k = 1:numel(kP)
        C.posVarsP(kP{k}) = C.prog.posP(kP{k});
    end
    app.S.cabStore{cab} = C;
    ok = true;
end
