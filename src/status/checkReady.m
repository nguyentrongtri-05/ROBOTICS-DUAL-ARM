function ok = checkReady(app)
    ok = false;
    if app.S.eStop
        showStatus(app, '[E-STOP ACTIVE] He thong dang DUNG KHAN CAP! Nhan RESET E-STOP de mo khoa.', 'err', false);
        return;
    end
    if ~isempty(app.S.alarm)
        showStatus(app, ['[ALARM] ', app.S.alarm, ' - nhan RESET truoc.'], 'err', false);
        return;
    end
    if ~app.S.servoOn
        showStatus(app, '[SERVO OFF] Vui long bat SERVO ON truoc khi dieu khien robot!', 'warn', false);
        return;
    end
    ok = true;
end
