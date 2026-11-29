function onBwd(app, ~, ~)
    if isBusy(app), return; end
    if ~strcmp(app.S.mode, 'TEACH')
        showStatus(app, '[BWD] FWD / BWD chi dung trong TEACH.', 'warn', false);
        return;
    end
    if ~checkReady(app), return; end
    syncFromText(app);
    kPrev = 0;
    for k = min(app.S.cursor, numel(app.S.prog.lines)) - 1:-1:1
        uk = upper(app.S.prog.lines{k});
        if ~isempty(regexp(uk, '^(MOVJ|MOVL|MOVC)\s', 'once')) && ~contains(uk, 'EXTA')
            kPrev = k;
            break;
        end
    end
    if kPrev == 0
        showStatus(app, '[BWD] Khong con diem di chuyen nao phia truoc con tro.', 'warn', false);
        return;
    end
    [rob, frame] = contextAt(app, kPrev);
    app.S.activeRobot = rob;
    app.UI.popRobot.Value = rob;
    app.S.runFrame = frame;
    app.S.shiftOn = false;
    app.S.busy = true;
    app.S.holdReq = false;
    showExecLine(app, kPrev);
    updateExecLabel(app, 'BWD');
    u = regexprep(upper(app.S.prog.lines{kPrev}), '^MOVC', 'MOVL');
    res = execMotion(app, u, kPrev, app.S.prog, false);
    app.S.busy = false;
    app.S.ctx = [];
    app.S.stack = {};
    resetTasks(app);
    if strcmp(res, 'next')
        showStatus(app, sprintf('[BWD] R%d da lui ve diem dong %04d.', rob, kPrev - 1), 'ok');
    end
    updateAll(app);
end
