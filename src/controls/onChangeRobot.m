function onChangeRobot(app, src, ~)
    if isBusy(app)
        src.Value = app.S.activeRobot;
        showStatus(app, '[BUSY] Khong doi robot khi dang chuyen dong.', 'warn', false);
        return;
    end
    app.S.activeRobot = src.Value;
    showStatus(app, sprintf('[SWITCH ROBOT] Dang dieu khien ROBOT %d (R%d).', app.S.activeRobot, app.S.activeRobot), 'ok');
    updateAll(app);
end
