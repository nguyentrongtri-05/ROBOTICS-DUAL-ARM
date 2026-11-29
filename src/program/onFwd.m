function onFwd(app, ~, ~)
    if isBusy(app), return; end
    if ~strcmp(app.S.mode, 'TEACH')
        showStatus(app, '[FWD] FWD / BWD chi dung trong TEACH (PLAY: dung START).', 'warn', false);
        return;
    end
    if ~checkReady(app), return; end
    syncFromText(app);
    if isempty(app.S.prog.lines), return; end
    if app.S.lab.id > 0
        app.S.lab.fwdSteps = app.S.lab.fwdSteps + 1;   % Bai 0 cham viec chay thu bang FWD
    end
    runProgram(app, true);
end
