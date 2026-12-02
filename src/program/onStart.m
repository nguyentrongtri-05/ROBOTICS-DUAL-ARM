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
    applyProdParams(app);   % so luong san xuat -> bien I010/I011/R010/R011 cua ca 2 tu
    if isempty(app.S.prog.lines)
        showStatus(app, '[START] Job trong!', 'warn', false);
        return;
    end
    if app.S.viewCab ~= 1
        % Tu 2: job chay nen, doc lap voi tu 1 (START tu 1 tren pendant TU 1)
        if strcmp(app.S.cycleMode, 'STEP')
            showStatus(app, '[TU 2] Chu ky STEP chua ho tro cho tu 2 trong mo phong - dung 1CYCLE / AUTO hoac FWD (TEACH).', 'warn', false);
            return;
        end
        startCabTask(app);
        return;
    end
    runProgram(app, strcmp(app.S.cycleMode, 'STEP'));
end
