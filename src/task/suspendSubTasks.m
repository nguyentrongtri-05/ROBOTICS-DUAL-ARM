function suspendSubTasks(app)
% SUSPENDSUBTASKS  Job chinh dung (HOLD / alarm / PAUSE / STEP): huy lenh cho dang do
%   cua task con. Khi START lai, task chay lai tu dong lenh do (giong job chinh:
%   chuyen dong bi HOLD se chay lai tu vi tri hien tai toi dich).
    for i = 1:numel(app.S.tasks)
        t = app.S.tasks{i};
        if isempty(t.op), continue; end
        if isfield(t.op, 'offOut') && t.op.offOut > 0
            setOutput(app, t.op.offOut, false);     % PULSE: tat ngo ra va coi nhu xong
            t.ctx.pc = t.opNextPc;
        end
        t.op = [];
        app.S.tasks{i} = t;
    end
    app.S.axisOwner = [-1 -1 -1];
end
