function res = moveRobot(app, rIdx, qGoal, linType, T, arcMid, untilCond)
    res = 'next';
    q0 = app.S.qDeg(rIdx, :);
    [~, T0] = fkR(app, rIdx, q0);
    [~, T1] = fkR(app, rIdx, qGoal);
    p0 = T0(1:3, 4);
    p1 = T1(1:3, 4);
    R0 = T0(1:3, 1:3);
    wRot = rotm2axangVec_local(R0' * T1(1:3, 1:3));
    arcFcn = [];
    if ~isempty(arcMid)
        arcFcn = makeArc3(p0, arcMid, p1);
    end
    qPrev = q0;
    nSteps = max(1, ceil(T / app.S.simDt - 1e-9));
    paceStart(app);
    for k = 1:nSteps
        if ~motionOk(app)
            res = 'hold';
            updateAll(app);
            return;
        end
        s = k / nSteps;
        uu = 0.5 * (1 - cos(pi * s));
        if k == nSteps
            q = qGoal;
        elseif strcmp(linType, 'MOVJ')
            q = q0 + uu * (qGoal - q0);
        else
            if isempty(arcFcn)
                p = p0 + uu * (p1 - p0);
            else
                p = arcFcn(uu);
            end
            Tst = eye(4);
            Tst(1:3, 1:3) = R0 * axang2rotm_local(uu * wRot);
            Tst(1:3, 4) = p;
            [q, ok] = ikR(app, rIdx, Tst, qPrev);
            if ~ok || max(abs(q - qPrev)) > 30
                q = q0 + uu * (qGoal - q0);
            end
        end
        [okS, why] = checkSafety(app, rIdx, q);
        if ~okS
            code = 4001;
            if contains(why, 'GIAO THOA'), code = 4002; end
            if contains(why, 'MOI TRUONG'), code = 4003; end
            raiseAlarm(app, code, why);
            res = 'alarm';
            return;
        end
        app.S.qDeg(rIdx, :) = q;
        qPrev = q;
        simTick(app);
        if ~isempty(untilCond) && evalCond(app, untilCond)
            showStatus(app, sprintf('[UNTIL] %s -> dung chuyen dong.', untilCond), 'ok');
            updateAll(app);
            return;
        end
    end
    updateAll(app);
end
