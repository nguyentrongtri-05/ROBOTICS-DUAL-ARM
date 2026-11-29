function onStart(app, ~, ~)
    if isBusy(app), return; end
    if ~strcmp(app.S.mode, 'PLAY')
        showStatus(app, '[START] Chi START duoc trong che do PLAY (TEACH: dung FWD / BWD).', 'warn', false);
        return;
    end
    if ~checkReady(app), return; end
    if ~getInput(app, 7)
        raiseAlarm(app, 1001, 'CUA AN TOAN MO (IN#7 = OFF) - khong the START');
        return;
    end
    syncFromText(app);
    if isempty(app.S.prog.lines)
        showStatus(app, '[START] Job trong!', 'warn', false);
        return;
    end
    runProgram(app, strcmp(app.S.cycleMode, 'STEP'));
end
