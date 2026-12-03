function onHold(app, ~, ~)
    stopJogHold(app);
    if cabRunning(app, app.S.viewCab)
        holdCabTask(app, app.S.viewCab, 'HOLD');
        updateAll(app);
    elseif app.S.running || app.S.busy
        app.S.holdReq = true;
        showStatus(app, '[HOLD] Dang dung robot...', 'warn');
    else
        showStatus(app, '[HOLD] Robot dang dung.', 'ok');
    end
end
