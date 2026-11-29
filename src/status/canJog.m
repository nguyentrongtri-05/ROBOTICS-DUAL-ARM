function ok = canJog(app)
    ok = false;
    if isBusy(app)
        showStatus(app, '[BUSY] Robot dang chuyen dong - nhan HOLD truoc.', 'warn', false);
        return;
    end
    if ~strcmp(app.S.mode, 'TEACH')
        showStatus(app, '[PLAY MODE] Chuyen sang TEACH de jog / day diem / sua job.', 'warn', false);
        return;
    end
    ok = checkReady(app);
end
