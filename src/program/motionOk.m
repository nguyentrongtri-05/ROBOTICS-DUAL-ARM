function ok = motionOk(app)
    ok = false;
    if isempty(app.fig) || ~isvalid(app.fig), return; end
    if app.S.holdReq || app.S.eStop || ~app.S.servoOn || ~isempty(app.S.alarm), return; end
    if app.S.running && strcmp(app.S.mode, 'PLAY') && ~getInput(app, 7)
        raiseAlarm(app, 1001, 'CUA AN TOAN MO TRONG KHI PLAY - robot dung');
        return;
    end
    ok = true;
end
