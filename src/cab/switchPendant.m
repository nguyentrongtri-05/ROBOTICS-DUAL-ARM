function ok = switchPendant(app, cab)
% SWITCHPENDANT  Doi Teach Pendant dang cam sang tu dieu khien cab (1 = R1, 2 = R2).
%   Moi tu co job, che do, OVR, bien rieng (cabFields). Tu kia van chay tiep neu dang PLAY
%   (tu 2 chay nen tren task 'cab'). Tu 1 dang PLAY chay chan (runProgram): yeu cau vong lap
%   dung o lenh dang do, chuyen job thanh task nen (detachMainToCab) roi moi doi pendant
%   (runProgram goi lai ham nay) -> tra ve false ngay. Khong doi duoc khi dang FWD / BWD / jog,
%   chu ky STEP, hoac job dang co task con PSTART (task con chi chay khi job chinh chay chan).
    ok = false;
    if cab == app.S.viewCab
        ok = true;
        return;
    end
    hasSub = any(cellfun(@(t) strcmp(t.kind, 'sub') && t.cab == app.S.viewCab, app.S.tasks));
    if app.S.running && ~app.S.busy && strcmp(app.S.mode, 'PLAY') && ~strcmp(app.S.cycleMode, 'STEP') && ~hasSub
        app.UI.popRobot.Value = app.S.viewCab;
        if app.S.detachTo == 0
            app.S.detachTo = cab;
            app.S.holdReq = true;
            showStatus(app, sprintf('[TP] TU %d chuyen sang chay nen, doi sang pendant TU %d...', ...
                app.S.viewCab, cab), 'ok');
        end
        return;
    end
    if app.S.running || app.S.busy
        if hasSub
            why = 'job dang co task con PSTART';
        else
            why = 'dang chay';
        end
        app.UI.popRobot.Value = app.S.viewCab;
        showStatus(app, sprintf('[TP] TU %d %s - nhan HOLD truoc khi doi sang pendant TU %d.', ...
            app.S.viewCab, why, cab), 'warn', false);
        return;
    end
    syncFromText(app);
    F = cabFields();
    C = struct();
    for k = 1:numel(F)
        C.(F{k}) = app.S.(F{k});
    end
    app.S.cabStore{app.S.viewCab} = C;
    N = app.S.cabStore{cab};
    for k = 1:numel(F)
        app.S.(F{k}) = N.(F{k});
    end
    app.S.cabStore{cab} = [];
    app.S.viewCab = cab;
    app.S.curCab = cab;
    refreshPendantView(app);
    st = 'TEACH';
    if cabRunning(app, cab), st = 'DANG CHAY'; end
    showStatus(app, sprintf('[TP] Dang cam Teach Pendant TU %d (%s) - job %s, %s.', ...
        cab, cabRobotText(cab), app.S.jobName, onOff(strcmp(st, 'DANG CHAY'), st, app.S.mode)), 'ok');
    ok = true;
end
