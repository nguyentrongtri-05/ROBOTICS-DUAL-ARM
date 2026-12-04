function onLabStart(app, ~, ~)
    if isBusy(app)
        showStatus(app, '[LAB] Nhan HOLD va doi robot dung truoc.', 'warn', false);
        return;
    end
    k = app.UI.popLab.Value;
    ex = getLabExercises(app.S.lab3Target, app.S.lab3Baseline, app.S.lab3Lot);
    if app.S.eStop
        showStatus(app, '[LAB] Nha E-STOP truoc khi bat dau bai.', 'warn', false);
        return;
    end
    restoreLabLot(app);
    resetCellState(app);
    app.S.fault.in1Stuck = false;
    set(app.G.hTarget, 'Visible', 'off');
    onSetMode(app, 'TEACH');
    onSelectCoord(app, 'WORLD');
    onChangeRobotIdx(app, 1);
    setCycleMode(app, '1CYCLE');
    switch ex(k).key
        case 'intro'
            setJobLines(app, ex(k).starter, false);
            onSelectCoord(app, 'JOINT');
        case 'jog'
            app.S.lab.targetT = app.S.T_world_user1 * trvec2tform_local([0.040, -0.060, 0.090]) * rotx_tform(pi);
            set(app.G.hTarget, 'Matrix', app.S.lab.targetT, 'Visible', 'on');
        case 'pick'
            setJobLines(app, ex(k).starter, false);
        case 'cycle'
            % Bai 3 xuat phat tu ban TUAN TU; sinh vien co the dung PSTART de chay song song
            % Moi tu 1 job: TU 1 LAB_WORKCELL_SEQ (R1), TU 2 LAB_SEQ_R2 (R2). Lo ngan S.lab3Lot phoi
            % (tra lai co lo cu khi doi bai / KET THUC BAI - restoreLabLot)
            app.S.lab.prevLot = app.S.prod.lotSize;
            app.S.prod.lotSize = app.S.lab3Lot;
            app.S.jobFile = fullfile(app.baseDir, 'LAB_WORKCELL_SEQ.JBI');
            app.S.jobName = 'LAB_WORKCELL_SEQ';
            setJobLines(app, getSequentialInformProgram(), false);
            setOverride(app, 100);
            cabLoadJob(app, 2, getBuiltinJob('LAB_SEQ_R2'), 'LAB_SEQ_R2', fullfile(app.baseDir, 'LAB_SEQ_R2.JBI'));
            app.S.cabStore{2}.ovrPct = 100;
            app.S.cabStore{2}.mode = 'TEACH';
            app.S.cabStore{2}.cycleMode = '1CYCLE';
        case 'fault'
            setJobLines(app, ex(k).starter, false);
            app.S.fault.in1Stuck = true;
    end
    app.S.rec.data = nan(10000, app.S.rec.nCols);
    app.S.rec.n = 0;
    app.S.lastRun = [];
    app.S.places = {};
    app.S.lab.id = k;
    app.S.lab.startSim = app.S.simTime;
    app.S.lab.startTime = datetime('now');
    app.S.lab.alarms = 0;
    app.S.lab.blocked = 0;
    app.S.lab.fwdSteps = 0;
    app.S.lab.result = {};
    app.UI.lblLabScore.String = sprintf('DANG LAM BAI %d - %s', ex(k).num, ex(k).title);
    app.UI.lstLabResult.String = {''};
    showStatus(app, sprintf('[LAB] Bat dau %s. Doc yeu cau trong tab THI NGHIEM.', ex(k).title), 'ok');
    logEvent(app, sprintf('Bat dau bai thi nghiem %d: %s', ex(k).num, ex(k).title));
    updateAll(app);
end
