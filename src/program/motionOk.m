function ok = motionOk(app)
% MOTIONOK  Robot duoc phep tiep tuc chay? HOLD cua pendant dang hien chi dung job cua tu do
%   (job cua tu khac - task 'cab' - khong bi anh huong); E-STOP, SERVO OFF, alarm dung ca cell.
    ok = false;
    if isempty(app.fig) || ~isvalid(app.fig), return; end
    isCab = app.S.curTask > 10;
    if (app.S.holdReq && ~isCab) || app.S.eStop || ~app.S.servoOn || ~isempty(app.S.alarm), return; end
    playing = isCab || (app.S.running && strcmp(app.S.mode, 'PLAY'));
    if playing && ~getInput(app, 7)
        raiseAlarm(app, 1001, 'CUA AN TOAN MO TRONG KHI PLAY - robot dung');
        return;
    end
    ok = true;
end
