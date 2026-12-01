function res = startSubTask(app, jobName, slot, pc)
% STARTSUBTASK  Lenh PSTART JOB:<ten> SUB<n>: chay job <ten> song song tren task con SUBn.
%   Task con thuoc cung tu dieu khien voi job goi (S.curCab) nen chi dieu khien duoc robot /
%   truc ngoai cua tu do: ///GROUP1 RBn khac robot cua tu -> AL2008.
    res = 'next';
    for i = 1:numel(app.S.tasks)
        if app.S.tasks{i}.slot == slot
            raiseAlarm(app, 2006, sprintf('PSTART: SUB%d dang chay JOB:%s (dong %04d) - dung PWAIT SUB%d truoc', ...
                slot, app.S.tasks{i}.job, pc - 1, slot));
            res = 'alarm';
            return;
        end
    end
    lines = loadSubJobLines(app, jobName);
    if isempty(lines)
        raiseAlarm(app, 2004, sprintf('PSTART: khong tim thay JOB:%s (%s.JBI)', jobName, jobName));
        res = 'alarm';
        return;
    end
    prog = compileJob(lines);
    if isempty(prog.name), prog.name = upper(jobName); end
    kP = keys(prog.posP);
    for k = 1:numel(kP)
        app.S.posVarsP(kP{k}) = prog.posP(kP{k});
    end
    rob = app.S.curCab;
    tokG = regexp(strjoin(cellstr(lines), newline), '///GROUP1\s+RB([12])', 'tokens', 'once', 'ignorecase');
    if ~isempty(tokG) && str2double(tokG{1}) ~= rob
        raiseAlarm(app, 2008, sprintf('PSTART JOB:%s: job khai bao ///GROUP1 RB%s nhung TU %d chi dieu khien %s (dong %04d)', ...
            jobName, tokG{1}, app.S.curCab, cabRobotText(app.S.curCab), pc - 1));
        res = 'alarm';
        return;
    end
    t = struct();
    t.slot = slot;
    t.kind = 'sub';
    t.cab = app.S.curCab;
    t.job = prog.name;
    t.ctx = struct('prog', prog, 'pc', 1, 'isMain', false);
    t.stack = {};
    t.pendingCall = [];
    t.robot = rob;
    t.frame = 'WORLD';
    t.shiftOn = false;
    t.shiftVec = [0; 0; 0];
    t.op = [];
    t.opNextPc = 1;
    t.state = 'run';
    t.line = '';
    % Nhan hien thi: job khong co lenh MOVx cho robot ma chi quay EXTA -> "Truc A"
    body = upper(strtrim(cellstr(lines)));
    isMov = ~cellfun(@isempty, regexp(body, '^(MOVJ|MOVL|MOVC|IMOV)(\s|$)', 'once')) & ...
        cellfun(@isempty, regexp(body, '^MOVJ\s+EXTA', 'once'));
    isExta = ~cellfun(@isempty, regexp(body, '^(MOVJ\s+EXTA\s*=|EXTA\s*=|ROTATE_A)', 'once'));
    t.label = sprintf('R%d', rob);
    if ~any(isMov) && any(isExta)
        t.label = 'Truc A';
    end
    app.S.tasks{end+1} = t;
    showStatus(app, sprintf('[PSTART] SUB%d chay JOB:%s song song (%s).', slot, prog.name, t.label), 'ok');
    logEvent(app, sprintf('PSTART JOB:%s SUB%d (%s)', prog.name, slot, t.label));
end
