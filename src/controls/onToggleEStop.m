function onToggleEStop(app, ~, ~)
    app.S.eStop = ~app.S.eStop;
    if app.S.eStop
        app.S.holdReq = true;
        app.S.servoOn = false;
        app.UI.btnEStop.String = 'RESET E-STOP';
        app.UI.btnEStop.BackgroundColor = [1.0 0.35 0.0];
        showStatus(app, '[EMERGENCY STOP] Da ngat Servo, dung chuong trinh va bang tai!', 'err');
    else
        app.UI.btnEStop.String = 'E-STOP';
        app.UI.btnEStop.BackgroundColor = [0.85 0.12 0.12];
        showStatus(app, '[E-STOP CLEARED] Hay nhan SERVO ON de tiep tuc.', 'warn');
    end
    updateServoButton(app);
    updateAll(app);
end
