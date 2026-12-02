function detachMainToCab(app)
% DETACHMAINTOCAB  Doi pendant khi job cua tu dang hien (tu 1) dang chay chan: chuyen job do
%   thanh task 'cab' chay NEN (nhu job cua tu 2), giu nguyen ngu canh: con tro dong, CALL stack,
%   robot (SETROBOT), he toa do, SFTON, che do chu ky va thoi diem bat dau chu ky.
%   Goi tu runProgram sau khi vong lap dung o lenh dang do (lenh do duoc chay lai tu dau trong
%   task nen: chuyen dong di tiep tu vi tri hien tai toi dich, giong HOLD roi START).
    cab = app.S.viewCab;
    idx = cabTaskIdx(app, cab);
    if idx > 0
        app.S.axisOwner(app.S.axisOwner == app.S.tasks{idx}.slot) = -1;
        app.S.tasks(idx) = [];
    end
    ctx = app.S.ctx;
    t = struct();
    t.slot = cabTaskId(cab);
    t.kind = 'cab';
    t.cab = cab;
    t.job = app.S.jobName;
    t.ctx = ctx;
    t.mainLines = app.S.prog.lines;
    t.stack = app.S.stack;
    t.pendingCall = app.S.pendingCall;
    t.robot = app.S.activeRobot;
    t.frame = app.S.runFrame;
    t.shiftOn = app.S.shiftOn;
    t.shiftVec = app.S.shiftVec;
    t.op = [];
    t.opNextPc = ctx.pc;
    t.state = 'run';
    t.line = '';
    t.label = sprintf('TU %d', cab);
    t.cycleMode = app.S.cycleMode;
    if isempty(app.S.cycleSimStart)
        t.cycleStart = app.S.simTime;
    else
        t.cycleStart = app.S.cycleSimStart;
    end
    app.S.tasks{end+1} = t;
    % Job chinh cua tu nay khong con chay chan: ngu canh nam trong task
    app.S.ctx = [];
    app.S.stack = {};
    app.S.cycleSimStart = [];
    app.S.lastWorldTic = tic;
    app.S.cellAccum = 0;
    logEvent(app, sprintf('TU %d: doi pendant khi dang chay - job %s chay tiep NEN tu dong %04d', ...
        cab, t.job, ctx.pc - 1));
    updateTaskLabel(app);
end
