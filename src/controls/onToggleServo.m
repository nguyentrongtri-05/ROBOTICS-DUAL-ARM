function onToggleServo(app, ~, ~)
    if app.S.eStop
        showStatus(app, '[LOCKED] Phai nha nut E-STOP truoc khi bat Servo!', 'err', false);
        return;
    end
    app.S.servoOn = ~app.S.servoOn;
    if app.S.servoOn
        showStatus(app, '[SERVO ON] Dong co 2 Robot da kich hoat.', 'ok');
    else
        app.S.holdReq = true;
        showStatus(app, '[SERVO OFF] Da ngat nguon Servo.', 'warn');
    end
    updateServoButton(app);
    updateAll(app);
end
