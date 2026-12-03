function res = moveRobot(app, rIdx, qGoal, linType, T, arcMid, untilCond)
% MOVEROBOT  Chay chuyen dong toi qGoal.
%   Job chinh / TEACH: chay chan toi khi xong (moi buoc goi simTick).
%   Task con PSTART (S.noBlock): chi tao lenh cho -> res = 'op', bo lap lich chay tung buoc.
    res = 'next';
    op = motionOpInit(app, rIdx, qGoal, linType, T, arcMid, untilCond);
    if app.S.noBlock
        app.S.pendingOp = op;
        res = 'op';
        return;
    end
    if ~claimAxis(app, rIdx)
        res = 'alarm';
        return;
    end
    if ~app.S.running, paceStart(app); end   % dang chay: giu moc dieu nhip cua runProgram
    while true
        if ~motionOk(app)
            res = 'hold';
            break;
        end
        [op, st] = motionOpStep(app, op);
        if strcmp(st, 'alarm')
            res = 'alarm';
            break;
        end
        if strcmp(st, 'until')
            break;
        end
        simTick(app);
        if strcmp(st, 'done')
            break;
        end
    end
    releaseAxis(app, rIdx);
    requestRedraw(app);
end
