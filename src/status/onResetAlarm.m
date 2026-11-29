function onResetAlarm(app, ~, ~)
    if app.S.eStop
        showStatus(app, '[RESET] Phai nha E-STOP (RESET E-STOP) truoc.', 'warn', false);
        return;
    end
    if isempty(app.S.alarm)
        showStatus(app, '[RESET] Khong co alarm dang hoat dong.', 'ok');
        return;
    end
    logEvent(app, ['RESET alarm: ', app.S.alarm]);
    app.S.alarm = '';
    hideHitBox(app);
    app.S.holdReq = false;
    showStatus(app, '[RESET] Da xoa alarm. Nhan START de chay tiep tu dong hien tai.', 'ok');
    updateAll(app);
end
