function updateAll(app)
    if isempty(app.fig) || ~isvalid(app.fig) || ~isfield(app.G, 'hLinkR1'), return; end

    % 1. FK 2 robot
    [TL1, Ttcp1] = fkR(app, 1, app.S.qDeg(1, :));
    [TL2, Ttcp2] = fkR(app, 2, app.S.qDeg(2, :));
    for k = 1:7
        set(app.G.hLinkR1(k), 'Matrix', TL1{k});
        set(app.G.hLinkR2(k), 'Matrix', TL2{k});
    end
    set(app.G.hTcpFrameR1, 'Matrix', Ttcp1);
    set(app.G.hTcpFrameR2, 'Matrix', Ttcp2);

    % 3. Phoi mau (dang hut: giu nguyen do lech luc hut; do: nam ngang)
    nS = numel(app.S.smp);
    for m = 1:numel(app.G.hSamples)
        if m > nS
            setIfChanged(app.G.hSamples(m), 'Visible', 'off');
            continue;
        end
        s = app.S.smp(m);
        switch s.state
            case 'r1_grip'
                s.pos = heldCenter(app, Ttcp1, m);
                app.S.smp(m).pos = s.pos;
            case 'r2_grip'
                s.pos = heldCenter(app, Ttcp2, m);
                app.S.smp(m).pos = s.pos;
        end
        if strcmp(s.state, 'fallen')
            set(app.G.hSamples(m), 'Matrix', trvec2tform_local(s.pos) * rotx_tform(pi/2));
        else
            set(app.G.hSamples(m), 'Matrix', trvec2tform_local(s.pos));
        end
        setIfChanged(app.G.hSamples(m), 'Visible', onOff(strcmp(s.state, 'none'), 'off', 'on'));
        set(app.G.hSampleLabels{m}, 'FaceColor', onOff(s.good, [0.96 0.96 0.96], [0.25 0.22 0.20]));
    end
    if isfield(app.G, 'hBinSamples')
        for b = 1:2
            for m = 1:numel(app.G.hBinSamples{b})
                setIfChanged(app.G.hBinSamples{b}(m), 'Visible', onOff(app.S.binN(b) >= m, 'on', 'off'));
            end
            setIfChanged(app.G.hBinText(b), 'String', sprintf('Thung loai %d (%d)', b, app.S.binN(b)));
        end
        if app.S.scan.done
            cLamp = onOff(app.S.scan.ok, [0.15 1.0 0.35], [1.0 0.15 0.15]);
        else
            cLamp = [0.30 0.32 0.35];
        end
        setIfChanged(app.G.hScanLamp, 'FaceColor', cLamp);
        setIfChanged(app.UI.btnNextNG, 'String', onOff(app.S.nextNG, 'MAU KE TIEP: LOI NHAN (NG)', 'MAU KE TIEP: THEO QUY LUAT'));
        setIfChanged(app.UI.btnNextNG, 'BackgroundColor', onOff(app.S.nextNG, [0.75 0.25 0.20], [0.40 0.30 0.45]));
    end

    % 3b. 4 khay mau (dang hut: theo TCP) & 2 ngan keo May phan tich
    Ttcp = {Ttcp1, Ttcp2};
    for r = 1:numel(app.S.racks)
        for m = 1:6
            setIfChanged(app.G.hRackSamples{r}(m), 'Visible', onOff(app.S.racks(r).slots(m), 'on', 'off'));
        end
        st = app.S.racks(r).state;
        if any(strcmp(st, {'r1_grip', 'r2_grip'}))
            app.S.racks(r).T = Ttcp{st(2) - '0'} * app.S.racks(r).gripT;
        end
        set(app.G.hRack(r), 'Matrix', app.S.racks(r).T);
    end
    for i = 1:numel(app.S.an)
        set(app.G.hDrawer(i), 'Matrix', trvec2tform_local([0, rackGeom().drawerTravel * app.S.an(i).pos, 0]));
    end
    set(app.G.hStop1, 'Matrix', trvec2tform_local([0, 0, onOff(app.S.out(4), 0, -0.032)]));
    rTxt = cell(1, numel(app.S.racks));
    for r = 1:numel(app.S.racks)
        rTxt{r} = sprintf('%s:%d %s', app.S.racks(r).name, nnz(app.S.racks(r).slots), rackWhere(app, r));
    end
    setIfChanged(app.UI.lblRacks, 'String', [strjoin(rTxt, ' | '), sprintf(' | LO %d/%d', app.S.lotFed, app.S.prod.lotSize)]);

    % 4. Vet TCP
    tcpP = {Ttcp1(1:3, 4)', Ttcp2(1:3, 4)'};
    hTr = [app.G.hTrailR1, app.G.hTrailR2];
    for r = 1:2
        tr = app.S.trail{r};
        if isempty(tr) || norm(tcpP{r} - tr(end, :)) > 0.002
            tr = [tr; tcpP{r}]; %#ok<AGROW>
            if size(tr, 1) > 300, tr(1, :) = []; end
            app.S.trail{r} = tr;
            set(hTr(r), 'XData', tr(:, 1), 'YData', tr(:, 2), 'ZData', tr(:, 3));
        end
    end

    % 5. Den thap, bang tai, may phan tich
    alarmOn = app.S.eStop || ~isempty(app.S.alarm);
    blinkOn = mod(floor(now * 86400 * 2), 2) == 0; %#ok<TNOW1>
    cRed = [0.40 0.16 0.15]; cYel = [0.42 0.38 0.16]; cGrn = [0.14 0.32 0.18];
    if alarmOn, cRed = [1.0 0.1 0.1]; end
    if ~alarmOn && (~app.S.servoOn || app.S.out(7) && blinkOn || (strcmp(app.S.mode, 'PLAY') && ~app.S.running))
        cYel = [1.0 0.85 0.1];
    end
    if ~alarmOn && app.S.servoOn
        if app.S.running, cGrn = [0.1 1.0 0.3]; else, cGrn = [0.08 0.55 0.18]; end
    end
    setIfChanged(app.G.hLightRed, 'FaceColor', cRed);
    setIfChanged(app.G.hLightYel, 'FaceColor', cYel);
    setIfChanged(app.G.hLightGreen, 'FaceColor', cGrn);
    setIfChanged(app.G.hBelt, 'FaceColor', onOff(app.S.out(3), [0.26 0.42 0.30], [0.20 0.22 0.24]));
    anBusy = ~strcmp({app.S.an.state}, 'open');
    otKich = [6 8];
    for i = 1:numel(app.S.an)
        if anBusy(i)
            cScr = onOff(blinkOn, [1.0 0.70 0.10], [0.55 0.38 0.06]);   % dang phan tich: nhap nhay vang
        else
            cScr = onOff(app.S.out(otKich(i)), [0.20 0.95 0.40], [0.10 0.65 0.85]);
        end
        setIfChanged(app.G.hAnalyzerScreen(i), 'FaceColor', cScr);
    end
    anBusy = any(anBusy);

    setIfChanged(app.G.hSafetyGlass, 'Visible', onOff(app.S.showSafetyGlass, 'on', 'off'));
    setIfChanged(app.G.hFramesGroup, 'Visible', onOff(app.S.showFrames, 'on', 'off'));
    setIfChanged(app.G.hZone, 'Visible', onOff(app.S.showZone && app.S.zoneEnable, 'on', 'off'));

    % 6. Sliders / o nhap / nut ngoai vi
    rIdx = app.S.activeRobot;
    qCur = app.S.qDeg(rIdx, :);
    for j = 1:6
        setIfChanged(app.UI.sldJoint(j), 'Value', qCur(j));
        setIfChanged(app.UI.edtJoint(j), 'String', sprintf('%.1f', qCur(j)));
    end
    setIfChanged(app.UI.btnGrip, 'String', sprintf('OT#%d HUT: %s', rIdx, onOff(app.S.out(rIdx))));
    setIfChanged(app.UI.btnGrip, 'BackgroundColor', onOff(app.S.out(rIdx), [0.15 0.72 0.35], [0.35 0.35 0.40]));
    setIfChanged(app.UI.btnConv1, 'String', sprintf('BANG TAI: %s', onOff(app.S.out(3))));
    setIfChanged(app.UI.btnConv1, 'BackgroundColor', onOff(app.S.out(3), [0.15 0.72 0.35], [0.14 0.40 0.28]));
    setIfChanged(app.UI.btnConv2, 'String', sprintf('CHAN T1: %s', onOff(app.S.out(4))));
    setIfChanged(app.UI.btnConv2, 'BackgroundColor', onOff(app.S.out(4), [0.15 0.72 0.35], [0.10 0.36 0.45]));
    setIfChanged(app.UI.btnDoor, 'String', onOff(app.S.doorClosed, 'CUA AN TOAN: DONG', 'CUA AN TOAN: MO'));
    setIfChanged(app.UI.btnDoor, 'BackgroundColor', onOff(app.S.doorClosed, [0.20 0.50 0.30], [0.75 0.25 0.15]));
    if anBusy
        setIfChanged(app.UI.btnAnalyzer, 'String', 'MAY PT: DANG PHAN TICH');
    else
        setIfChanged(app.UI.btnAnalyzer, 'String', onOff(app.S.analyzerReady, 'MAY PT: SAN SANG', 'MAY PT: BAN'));
    end

    % 7. Den I/O
    % (nhin tu tu dang hien; I/O noi vao tu kia ve mo, ghi [TU k])
    [outVals, inVals, inForced] = ioViewVals(app);
    vc = app.S.viewCab;
    ioSnap = [outVals, inVals, inForced, app.S.fault.in1Stuck, vc];
    if ~isfield(app.S, 'ioCache') || ~isequal(ioSnap, app.S.ioCache)
        app.S.ioCache = ioSnap;
        outNames = getOutputNames();
        inNames = getInputNames();
        cOff = [0.30 0.30 0.34];
        cFgn = [0.17 0.17 0.19];   % nen I/O cua tu kia
        for n = 1:numel(outNames)
            if ioWired('OT', n, vc)
                set(app.UI.btnOut(n), 'String', sprintf('OT#(%d) %-19s %s', n, outNames{n}, onOff(outVals(n))), ...
                    'BackgroundColor', onOff(outVals(n), [0.15 0.65 0.30], cOff), 'ForegroundColor', 'w');
            else
                set(app.UI.btnOut(n), 'String', sprintf('OT#(%d) %-19s [TU %d] %s', n, outNames{n}, 3 - vc, onOff(outVals(n))), ...
                    'BackgroundColor', cFgn, 'ForegroundColor', onOff(outVals(n), [0.45 0.80 0.50], [0.55 0.55 0.58]));
            end
        end
        for n = 1:numel(inNames)
            fTag = '';
            if inForced(n), fTag = ' (F)'; end
            if n == 1 && app.S.fault.in1Stuck, fTag = ' (LOI)'; end
            if ioWired('IN', n, vc)
                inBg = onOff(inVals(n), [0.15 0.55 0.75], cOff);
                if inForced(n), inBg = onOff(inVals(n), [0.70 0.45 0.10], [0.45 0.30 0.20]); end
                set(app.UI.btnIn(n), 'String', sprintf('IN#(%d) %-19s %s%s', n, inNames{n}, onOff(inVals(n)), fTag), ...
                    'BackgroundColor', inBg, 'ForegroundColor', 'w');
            else
                set(app.UI.btnIn(n), 'String', sprintf('IN#(%d) %-19s [TU %d] %s%s', n, inNames{n}, 3 - vc, onOff(inVals(n)), fTag), ...
                    'BackgroundColor', cFgn, 'ForegroundColor', onOff(inVals(n), [0.45 0.75 0.95], [0.55 0.55 0.58]));
            end
        end
    end
    refreshRegList(app, false);

    % 8. Man hinh LCD
    if rIdx == 1, T_tcp = Ttcp1; else, T_tcp = Ttcp2; end
    if strcmp(app.S.coordMode, 'USER1')
        T_disp = inv_tform(app.S.T_world_user1) * T_tcp;
        frameTag = sprintf('R%d USER#1', rIdx);
    else
        T_disp = T_tcp;
        frameTag = sprintf('R%d WORLD ', rIdx);
    end
    posMM = T_disp(1:3, 4) * 1000;
    rpyDeg = rad2deg(rotm2rpy_local(T_disp(1:3, 1:3)));
    setIfChanged(app.UI.lblJointDRO, 'String', sprintf( ...
        'R%d JOINT: S:%6.1f° | L:%6.1f° | U:%6.1f° | R:%6.1f° | B:%6.1f° | T:%6.1f°', rIdx, qCur));
    setIfChanged(app.UI.lblCartDRO, 'String', sprintf( ...
        '%s: X:%6.1f Y:%6.1f Z:%6.1f mm | Rx:%6.1f° Ry:%6.1f° Rz:%6.1f°', frameTag, posMM, rpyDeg));
    setIfChanged(app.UI.lblIODRO, 'String', sprintf( ...
        'TU %d | OT1-10:%s | IN1-12:%s | I002:%3d | KHAY TU:%d mau | SFT:%s', ...
        vc, sprintf('%d', outVals), sprintf('%d', inVals), app.S.regI(3), ...
        nnz([app.S.racks([app.S.racks.side] == vc).slots]), onOff(app.S.shiftOn)));
    if app.S.running
        runState = 'RUNNING';
    elseif app.S.busy
        runState = 'MOVING';
    elseif ~isempty(app.S.ctx)
        runState = 'HOLD';
    else
        runState = 'IDLE';
    end
    if ~isempty(app.S.cycleSimStart) && app.S.running
        tCyc = app.S.simTime - app.S.cycleSimStart;
    else
        tCyc = app.S.lastCycleTime;
    end
    if ~isempty(app.S.alarm)
        runLine = sprintf('!! %s  (nhan RESET)', app.S.alarm);
    else
        spdNames = {'INCH', 'LOW', 'MED', 'HIGH'};
        runLine = sprintf('%s | %s | JOB:%s | %s | SPD:%s OVR:%d%% | CK#%d %.2fs | t=%.2fs', ...
            app.S.mode, runState, app.S.jobName, app.S.cycleMode, spdNames{app.S.spdLevel}, app.S.ovrPct, app.S.cycleCount, tCyc, app.S.simTime);
    end
    setIfChanged(app.UI.lblRunDRO, 'String', runLine);
    setIfChanged(app.UI.lblRunDRO, 'ForegroundColor', onOff(isempty(app.S.alarm), [0.55 0.90 1.0], [1.0 0.45 0.45]));

    % 9. Tab du lieu
    if app.S.rec.n > 0
        recSpan = app.S.rec.data(app.S.rec.n, 1) - app.S.rec.data(1, 1);
    else
        recSpan = 0;
    end
    setIfChanged(app.UI.lblSimInfo, 'String', sprintf( ...
        'Dong ho mo phong t = %.2f s  |  Ban ghi: %d dong (%.1f s)  |  Chu ky gan nhat: %.2f s', ...
        app.S.simTime, app.S.rec.n, recSpan, app.S.lastCycleTime));

    % 10. Bang DONG HOC (FK / IK / Jacobi) - chi khi dang hien
    updateKinPanel(app);

    drawnow limitrate;
end

function s = rackWhere(app, r)
    % Vi tri khay r hien tren thanh jog
    switch app.S.racks(r).state
        case 'fill', s = 'xep';
        case 'out', s = 'ra';
        case {'r1_grip', 'r2_grip'}, s = sprintf('@R%s', app.S.racks(r).state(2));
        case {'drawer', 'inside'}, s = '@PT';
        otherwise, s = '@ban';
    end
end
