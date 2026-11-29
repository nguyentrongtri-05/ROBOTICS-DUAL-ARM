function res = runTeachMove(app, rIdx, qGoal, mtype, spd)
    app.S.busy = true;
    app.S.holdReq = false;
    if strcmp(mtype, 'MOVJ')
        u = sprintf('MOVJ VJ=%.1f', spd);
    else
        u = sprintf('MOVL V=%.1f', spd);
    end
    T = motionDuration(app, mtype, u, app.S.qDeg(rIdx, :), qGoal, rIdx, []);
    res = moveRobot(app, rIdx, qGoal, mtype, T, [], '');
    app.S.busy = false;
    if strcmp(res, 'hold') && isempty(app.S.alarm) && ~app.S.eStop
        showStatus(app, '[HOLD] Da dung chuyen dong.', 'warn', false);
    end
    app.S.holdReq = false;
    updateAll(app);
end
