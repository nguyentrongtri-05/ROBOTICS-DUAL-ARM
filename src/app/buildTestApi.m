function api = buildTestApi(app)
% BUILDTESTAPI  Tap ham dieu khien ung dung bang code (phuc vu kiem thu tu dong).
%   api = buildTestApi(app) tra ve struct cac function handle, vd:
%       api = motomini_teach_pendant();
%       api.setMode('PLAY'); api.start(); st = api.getState();
%   Khong anh huong khi dung giao dien binh thuong.

    api.fig        = app.fig;
    api.getState   = @() app.S;
    api.statusText = @() app.UI.lblStatus.String;
    api.setMode    = @(m) onSetMode(app, m);
    api.start      = @() onStart(app, [], []);
    api.hold       = @() onHold(app, [], []);
    api.fwd        = @() onFwd(app, [], []);
    api.bwd        = @() onBwd(app, [], []);
    api.setCycle   = @(m) setCycleMode(app, m);
    api.setOvr     = @(p) setOverride(app, p);
    api.jogJoint   = @(jIdx, dirSign) onStepJoint(app, jIdx, dirSign);
    api.jogCart    = @(axisIdx, dirSign) onCartesianJog(app, axisIdx, dirSign);
    api.selectCoord = @(modeStr) onSelectCoord(app, modeStr);
    api.selectRobot = @(r) onChangeRobotIdx(app, r);
    api.selectTP   = @(cab) switchPendant(app, cab);       % cam pendant TU 1 / TU 2
    api.runCell    = @(tMax) runCellFor(app, tMax);         % chay nen cac tu dang START toi khi xong / het tMax (s mo phong)
    api.loadSample = @() onLoadDefaultInform(app, [], []);  % nap job mau cho ca 2 tu
    api.teach      = @(type) onTeachMove(app, type);
    api.modifyPos  = @() onModifyPos(app, [], []);
    api.setCursor  = @(i) setCursor(app, i);
    api.setJob     = @(lines) setJobLines(app, lines, true);
    api.insertLine = @(txt) insertInstrLines(app, {txt});
    api.check      = @() onCheckJob(app, [], []);
    api.setOutput  = @(n, val) setOutput(app, n, val);
    api.getInput   = @(n) getInput(app, n);
    api.forceInput = @(n, v) forceInput(app, n, v);
    api.resetAlarm = @() onResetAlarm(app, [], []);
    api.goHome     = @() onGoHome(app, [], []);
    api.close      = @() onCloseFigure(app, [], []);
    api.setSimSpeed = @(f) setSimSpeed(app, f);
    api.showPendant = @(tf) onTogglePendant(app, [], [], tf);   % true/false; [] = dao trang thai
    api.kinPanel   = @(tf) onToggleKinPanel(app, [], [], tf);  % bang DONG HOC: true/false; [] = dao trang thai
    api.jacobian   = @(rIdx, qDeg) jacobianR(app, rIdx, qDeg);
    api.fk         = @(rIdx, qDeg) fkR(app, rIdx, qDeg);
    api.ik         = @(rIdx, T_goal, qSeedDeg) ikR(app, rIdx, T_goal, qSeedDeg);
    api.setJoints  = @(rIdx, qNew) applyJogJoints(app, rIdx, qNew);
    api.exportCSV  = @(p) exportCSVTo(app, p);
    api.plotData   = @() onPlotData(app, [], []);
    api.labStart   = @(k) labStartApi(app, k);
    api.labGrade   = @() onLabGrade(app, [], []);
    api.labReport  = @(p) writeLabReport(app, p);
    api.getApp     = @() app;      % truy cap truc tiep trang thai (chi dung cho kiem thu)
end

function labStartApi(app, k)
    app.UI.popLab.Value = k;
    onLabSelect(app, app.UI.popLab, []);
    onLabStart(app, [], []);
end

function runCellFor(app, tMax)
    % Buoc mo phong (khong theo thoi gian thuc) khi chi con job cua tu khac chay nen
    if nargin < 2 || isempty(tMax), tMax = 120; end
    t0 = app.S.simTime;
    app.S.inCell = true;     % bo dinh thoi the gioi khong buoc chen giua (drawnow trong updateAll)
    c = onCleanup(@() setInCell(app));
    while cabRunning(app, 0) && app.S.simTime - t0 < tMax
        cellStep(app);
    end
    clear c;
    app.S.lastWorldTic = tic;
    updateAll(app);
end

function setInCell(app)
    if isvalid(app), app.S.inCell = false; end
end
