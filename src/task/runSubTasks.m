function runSubTasks(app)
% RUNSUBTASKS  Chay cac task con (PSTART) them 1 nhip mo phong (S.simDt).
%   Goi tu simTick (va advanceInstr) trong khi job chinh dang chay o PLAY.
%   Moi task co ngu canh rieng (con tro dong, CALL stack, robot, he toa do, SFTON);
%   ngu canh duoc nap vao app.S trong luc task chay roi tra lai cho job chinh,
%   nen execInstr / execMotion dung chung cho ca job chinh va task con.
    if isempty(app.S.tasks) || app.S.inSubTick || ~app.S.running || ~strcmp(app.S.mode, 'PLAY')
        return;
    end
    app.S.inSubTick = true;
    M = saveMain(app);
    try
        for i = 1:numel(app.S.tasks)
            t = app.S.tasks{i};
            if ~strcmp(t.state, 'run'), continue; end
            if ~motionOk(app), break; end
            loadTask(app, t);
            app.S.curTask = t.slot;
            app.S.noBlock = true;
            t = stepSubTask(app, t);
            app.S.noBlock = false;
            app.S.curTask = 0;
            t = storeTask(app, t);
            app.S.tasks{i} = t;
        end
    catch ME
        app.S.noBlock = false;
        app.S.curTask = 0;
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
end

function restoreMain(app, M)
    app.S.ctx = M.ctx;
    app.S.stack = M.stack;
    app.S.pendingCall = M.pendingCall;
    app.S.activeRobot = M.robot;
    app.S.runFrame = M.frame;
    app.S.shiftOn = M.shiftOn;
    app.S.shiftVec = M.shiftVec;
    if app.UI.popRobot.Value ~= M.robot
        app.UI.popRobot.Value = M.robot;
    end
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
