function ok = switchPendant(app, cab)
% SWITCHPENDANT  Doi Teach Pendant dang cam sang tu dieu khien cab (1 = R1 + Truc A, 2 = R2).
%   Moi tu co job, che do, OVR, bien rieng (cabFields). Tu kia van chay tiep neu dang PLAY
%   (tu 2 chay nen tren task 'cab'). Khong doi duoc khi job cua tu dang hien chay kieu chan
%   (tu 1 dang PLAY / FWD) - nhan HOLD truoc.
    ok = false;
    if cab == app.S.viewCab
        ok = true;
        return;
    end
    if app.S.running || app.S.busy
        app.UI.popRobot.Value = app.S.viewCab;
        showStatus(app, sprintf('[TP] TU %d dang chay - nhan HOLD truoc khi doi sang pendant TU %d.', ...
            app.S.viewCab, cab), 'warn', false);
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
