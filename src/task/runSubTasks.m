function runSubTasks(app)
% RUNSUBTASKS  Chay cac task song song them 1 nhip mo phong (S.simDt).
%   Hai loai task trong S.tasks:
%     'sub' - task con PSTART cua job dang chay (cung tu dieu khien), chi chay khi job
%             chinh dang chay o PLAY;
%     'cab' - job cua TU DIEU KHIEN KHAC (tu 2, START tren pendant cua tu do), chay doc lap
%             voi job chinh, co bien I/B/R/P va I/O rieng (cabEnterVars, S.curCab).
%   Goi tu simTick / advanceInstr (job chinh dang chay) va cellStep (job chinh dung).
%   Moi task co ngu canh rieng (con tro dong, CALL stack, robot, he toa do, SFTON);
%   ngu canh duoc nap vao app.S trong luc task chay roi tra lai, nen execInstr /
%   execMotion dung chung cho moi task.
    if isempty(app.S.tasks) || app.S.inSubTick
        return;
    end
    mainPlay = app.S.running && strcmp(app.S.mode, 'PLAY');
    app.S.inSubTick = true;
    M = saveMain(app);
    V = [];
    tCab = 0;
    try
        for i = 1:numel(app.S.tasks)
            t = app.S.tasks{i};
            if ~strcmp(t.state, 'run'), continue; end
            if strcmp(t.kind, 'sub') && ~mainPlay, continue; end
            app.S.curTask = t.slot;
            app.S.curCab = t.cab;
            if ~motionOk(app)
                app.S.curTask = 0;
                app.S.curCab = M.cab;
                if strcmp(t.kind, 'cab') && (~isempty(app.S.alarm) || app.S.eStop || ~app.S.servoOn)
                    holdCabTask(app, t.cab, 'DUNG');
                end
                continue;
            end
            tCab = t.cab;
            V = cabEnterVars(app, t.cab);
            loadTask(app, t);
            app.S.noBlock = true;
            t = stepSubTask(app, t);
            app.S.noBlock = false;
            t = storeTask(app, t);
            cabLeaveVars(app, t.cab, V);
            V = [];
            app.S.curTask = 0;
            app.S.curCab = M.cab;
            % task co the da bi HOLD trong luc chay (alarm / PAUSE) -> giu trang thai moi nhat
            if strcmp(app.S.tasks{i}.state, 'hold') && strcmp(t.state, 'run')
                t.state = 'hold';
                t.op = [];
            end
            app.S.tasks{i} = t;
            if strcmp(t.kind, 'cab') && t.cab == M.cab && t.ctx.isMain
                showExecLine(app, t.ctx.pc);
            end
        end
    catch ME
        app.S.noBlock = false;
        if ~isempty(V), cabLeaveVars(app, tCab, V); end
        app.S.curTask = 0;
        app.S.curCab = M.cab;
        restoreMain(app, M);
        app.S.inSubTick = false;
        rethrow(ME);
    end
    restoreMain(app, M);
    app.S.inSubTick = false;
    done = cellfun(@(t) strcmp(t.state, 'done'), app.S.tasks);
    app.S.tasks(done) = [];
    updateTaskLabel(app);
end

function M = saveMain(app)
    M.ctx = app.S.ctx;
    M.stack = app.S.stack;
    M.pendingCall = app.S.pendingCall;
    M.robot = app.S.activeRobot;
    M.frame = app.S.runFrame;
    M.shiftOn = app.S.shiftOn;
    M.shiftVec = app.S.shiftVec;
    M.coordMode = app.S.coordMode;
    M.cab = app.S.viewCab;
end

function restoreMain(app, M)
    app.S.ctx = M.ctx;
    app.S.stack = M.stack;
    app.S.pendingCall = M.pendingCall;
    app.S.activeRobot = M.robot;
    app.S.runFrame = M.frame;
    app.S.shiftOn = M.shiftOn;
    app.S.shiftVec = M.shiftVec;
    if ~strcmp(app.S.coordMode, M.coordMode)
        app.S.coordMode = M.coordMode;
        updateCoordButtons(app);
    end
end

function loadTask(app, t)
    app.S.ctx = t.ctx;
    app.S.stack = t.stack;
    app.S.pendingCall = t.pendingCall;
    app.S.activeRobot = t.robot;
    app.S.runFrame = t.frame;
    app.S.shiftOn = t.shiftOn;
    app.S.shiftVec = t.shiftVec;
end

function t = storeTask(app, t)
    t.ctx = app.S.ctx;
    t.stack = app.S.stack;
    t.pendingCall = app.S.pendingCall;
    t.robot = app.S.activeRobot;
    t.frame = app.S.runFrame;
    t.shiftOn = app.S.shiftOn;
    t.shiftVec = app.S.shiftVec;
end
