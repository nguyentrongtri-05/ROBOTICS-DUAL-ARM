function onSetMode(app, m)
    if isBusy(app)
        showStatus(app, '[MODE] Nhan HOLD va doi robot dung truoc khi doi che do.', 'warn', false);
        return;
    end
    if strcmp(app.S.mode, m), return; end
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
