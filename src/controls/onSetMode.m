function onSetMode(app, m)
    if isBusy(app)
        showStatus(app, '[MODE] Nhan HOLD va doi robot dung truoc khi doi che do.', 'warn', false);
        return;
    end
    if strcmp(app.S.mode, m), return; end
    % Job tu 2 dang HOLD (task nen): ve TEACH -> bo task, con tro dung tai dong dang dung
    idx = cabTaskIdx(app, app.S.viewCab);
    if idx > 0 && strcmp(m, 'TEACH')
        t = app.S.tasks{idx};
        if t.ctx.isMain
            app.S.cursor = max(1, min(t.ctx.pc, numel(app.S.prog.lines)));
        end
        app.S.tasks(idx) = [];
        app.S.axisOwner(app.S.axisOwner == t.slot) = -1;
        app.S.ctx = [];
        app.S.stack = {};
        updateTaskLabel(app);
    end
    app.S.mode = m;
    app.S.holdReq = false;
    updateModeButtons(app);
    if strcmp(m, 'PLAY')
        showStatus(app, '[PLAY] Jog bi khoa. Chon CHU KY roi nhan START de chay tu dong con tro.', 'ok');
    else
        showStatus(app, '[TEACH] Cho phep Jog, day diem, sua Job, FWD/BWD.', 'ok');
    end
    logEvent(app, ['Chuyen che do: ', m]);
    updateAll(app);
end
