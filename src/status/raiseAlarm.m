function raiseAlarm(app, code, msg)
    app.S.alarm = sprintf('AL%04d %s', code, msg);
    app.S.holdReq = true;
    if app.S.lab.id > 0
        app.S.lab.alarms = app.S.lab.alarms + 1;
    end
    if app.S.running && ~isempty(app.S.lastRun)
        app.S.lastRun.alarms = app.S.lastRun.alarms + 1;
    end
    showStatus(app, ['[ALARM ', app.S.alarm, ']  -> Khac phuc roi nhan RESET'], 'err');
    updateAll(app);
end
