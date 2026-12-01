function suspendSubTasks(app)
% SUSPENDSUBTASKS  Job chinh dung (HOLD / alarm / PAUSE / STEP): huy lenh cho dang do
%   cua task con PSTART. Khi START lai, task chay lai tu dong lenh do (giong job chinh:
%   chuyen dong bi HOLD se chay lai tu vi tri hien tai toi dich).
%   Job cua tu dieu khien khac (task 'cab') chay doc lap - chi dung khi alarm / E-STOP / SERVO OFF.
    for i = 1:numel(app.S.tasks)
        t = app.S.tasks{i};
        if strcmp(t.kind, 'cab'), continue; end
        if ~isempty(t.op)
            if isfield(t.op, 'offOut') && t.op.offOut > 0
                setOutput(app, t.op.offOut, false);     % PULSE: tat ngo ra va coi nhu xong
                t.ctx.pc = t.opNextPc;
            end
            t.op = [];
        end
        app.S.axisOwner(app.S.axisOwner == t.slot) = -1;
        app.S.tasks{i} = t;
    end
    app.S.axisOwner(app.S.axisOwner == 0) = -1;
    if ~isempty(app.S.alarm) || app.S.eStop || ~app.S.servoOn
        for cab = 1:2
            holdCabTask(app, cab, 'DUNG');
        end
    end
end
