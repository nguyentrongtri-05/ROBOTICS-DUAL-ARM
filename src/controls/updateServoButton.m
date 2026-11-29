function updateServoButton(app)
    if app.S.servoOn
        app.UI.btnServo.String = 'SERVO: ON';
        app.UI.btnServo.BackgroundColor = [0.12 0.68 0.28];
    else
        app.UI.btnServo.String = 'SERVO: OFF';
        app.UI.btnServo.BackgroundColor = [0.45 0.45 0.45];
    end
end
