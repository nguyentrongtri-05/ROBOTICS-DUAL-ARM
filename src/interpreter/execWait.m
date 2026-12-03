function res = execWait(app, condStr, tStr, pc)
    res = 'next';
    [~, valid] = evalCond(app, condStr);
    if ~valid
        raiseAlarm(app, 2001, sprintf('WAIT sai cu phap (dong %04d): %s', pc - 1, condStr));
        res = 'alarm';
        return;
    end
    tmo = inf;
    if ~isempty(tStr), tmo = str2double(tStr); end
    if app.S.noBlock
        % Task con: tao lenh cho, bo lap lich kiem tra moi nhip
        if ~evalCond(app, condStr)
            app.S.pendingOp = struct('type', 'wait', 'cond', condStr, 't0', app.S.simTime, 'tmo', tmo);
            res = 'op';
        end
        return;
    end
    t0 = app.S.simTime;
    shown = false;
    if ~app.S.running, paceStart(app); end   % dang chay: giu moc dieu nhip cua runProgram
    while true
        if evalCond(app, condStr), return; end
        if app.S.simTime - t0 >= tmo - 1e-9
            showStatus(app, sprintf('[WAIT TIMEOUT] %s sau %.1f s - tiep tuc.', condStr, tmo), 'warn');
            return;
        end
        if ~shown
            showStatus(app, sprintf('[WAIT] Dang cho %s ...', condStr), 'ok');
            shown = true;
        end
        if ~motionOk(app)
            res = 'hold';
            return;
        end
        simTick(app);
    end
end
