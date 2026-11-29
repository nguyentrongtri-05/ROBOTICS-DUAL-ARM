function ok = canEdit(app)
    ok = false;
    if isBusy(app)
        showStatus(app, '[BUSY] Khong the sua Job khi dang chay - nhan HOLD truoc.', 'warn', false);
        return;
    end
    if ~strcmp(app.S.mode, 'TEACH')
        showStatus(app, '[PLAY MODE] Chi sua Job trong che do TEACH.', 'warn', false);
        return;
    end
    ok = true;
end
