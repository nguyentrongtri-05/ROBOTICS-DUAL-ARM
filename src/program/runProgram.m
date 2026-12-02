function runProgram(app, singleStep)
    app.S.running = true;
    app.S.holdReq = false;
    app.S.detachTo = 0;
    freshStart = isempty(app.S.ctx);
    if freshStart
        resetTasks(app);
    end
    ensureContext(app);
    isPlay = strcmp(app.S.mode, 'PLAY');
    if freshStart || isempty(app.S.lastRun)
        app.S.lastRun = newRunRecord(app);
    end
    app.S.lastRun.mode = app.S.mode;
    app.S.lastRun.minOvr = min(app.S.lastRun.minOvr, app.S.ovrPct);
    if isPlay && isempty(app.S.cycleSimStart)
        app.S.cycleSimStart = app.S.simTime;
    end
    if isPlay && ~singleStep
        showStatus(app, sprintf('[PLAY] Dang chay JOB %s (%s, OVR %d%%)...', app.S.jobName, app.S.cycleMode, app.S.ovrPct), 'ok');
        logEvent(app, sprintf('START job %s tu dong %04d (%s)', app.S.jobName, app.S.ctx.pc - 1, app.S.cycleMode));
    end
    paceStart(app);
    stopReason = 'hold'; %#ok<NASGU>
    while true
        if isempty(app.fig) || ~isvalid(app.fig), return; end
        if ~motionOk(app)
            stopReason = 'hold';
            break;
        end
        [res, didWork] = execStep(app);
        if strcmp(res, 'end') && ~isempty(app.S.tasks)
            % Job chinh toi END: cho cac task con PSTART chay xong (nhu PWAIT)
            if strcmp(waitSubTasks(app, 0), 'hold')
                stopReason = 'hold';
                break;
            end
        end
        if strcmp(res, 'end')
            if isPlay
                app.S.cycleCount = app.S.cycleCount + 1;
                if ~isempty(app.S.cycleSimStart)
                    app.S.lastCycleTime = app.S.simTime - app.S.cycleSimStart;
                end
                app.S.lastRun.cycleTimes(end+1) = app.S.lastCycleTime;
                app.S.cycleSimStart = [];
                logEvent(app, sprintf('Ket thuc chu ky #%d cua %s - %.2f s (mo phong)', app.S.cycleCount, app.S.jobName, app.S.lastCycleTime));
                if strcmp(app.S.cycleMode, 'AUTO') && ~singleStep
                    app.S.ctx = struct('prog', app.S.prog, 'pc', 1, 'isMain', true);
                    app.S.stack = {};
                    app.S.cycleSimStart = app.S.simTime;
                    continue;
                end
            end
            app.S.ctx = [];
            app.S.stack = {};
            showExecLine(app, 1);
            stopReason = 'end';
            break;
        elseif any(strcmp(res, {'pause', 'alarm', 'hold'}))
            stopReason = res;
            break;
        end
        if didWork
            advanceInstr(app);
        end
        if singleStep && didWork
            stopReason = 'step';
            break;
        end
    end
    if ~strcmp(stopReason, 'end')
        suspendSubTasks(app);
    end
    toCab = app.S.detachTo;
    app.S.detachTo = 0;
    if toCab > 0 && strcmp(stopReason, 'hold') && isempty(app.S.alarm) && ~app.S.eStop && app.S.servoOn
        % Doi pendant khi dang chay: job chay tiep NEN tu lenh dang do, roi moi doi pendant
        app.S.running = false;
        app.S.holdReq = false;
        detachMainToCab(app);
        switchPendant(app, toCab);
        updateAll(app);
        return;
    end
    app.S.running = false;
    app.S.lastRun.endSim = app.S.simTime;
    app.S.lastRun.stopReason = stopReason;
    switch stopReason
        case 'end'
            if isPlay
                showStatus(app, sprintf('[END] Hoan thanh JOB %s - chu ky #%d: %.2f s (mo phong).', ...
                    app.S.jobName, app.S.cycleCount, app.S.lastCycleTime), 'ok');
            else
                showStatus(app, '[END] Da toi END - con tro ve dong 0000.', 'ok');
            end
        case 'hold'
            if isempty(app.S.alarm) && ~app.S.eStop && app.S.servoOn
                showStatus(app, sprintf('[HOLD] Tam dung tai dong %04d. Nhan START / FWD de chay tiep.', ...
                    app.S.cursor - 1), 'warn');
            end
        case 'step'
            updateExecLabel(app, 'STEP');
    end
    app.S.holdReq = false;
    updateLineEditFromCursor(app);
    updateAll(app);
end
