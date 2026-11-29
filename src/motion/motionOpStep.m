function [op, st] = motionOpStep(app, op)
% MOTIONOPSTEP  Tien chuyen dong them 1 buoc mo phong (S.simDt).
%   st = 'run'   con buoc tiep theo
%        'done'  da toi dich
%        'until' dieu kien UNTIL thoa -> dung som (buoc nay khong di chuyen)
%        'alarm' vi pham an toan (da raiseAlarm)
    st = 'run';
    if op.k > 0 && ~isempty(op.untilCond) && evalCond(app, op.untilCond)
        showStatus(app, sprintf('[UNTIL] %s -> dung chuyen dong.', op.untilCond), 'ok');
        st = 'until';
        return;
    end
    op.k = op.k + 1;
    rIdx = op.rIdx;
    s = op.k / op.nSteps;
    uu = 0.5 * (1 - cos(pi * s));
    if op.k >= op.nSteps
        q = op.qGoal;
    elseif strcmp(op.linType, 'MOVJ')
        q = op.q0 + uu * (op.qGoal - op.q0);
    else
        if isempty(op.arcFcn)
            p = op.p0 + uu * (op.p1 - op.p0);
        else
            p = op.arcFcn(uu);
        end
        Tst = eye(4);
        Tst(1:3, 1:3) = op.R0 * axang2rotm_local(uu * op.wRot);
        Tst(1:3, 4) = p;
        [q, ok] = ikR(app, rIdx, Tst, op.qPrev);
        if ~ok || max(abs(q - op.qPrev)) > 30
            q = op.q0 + uu * (op.qGoal - op.q0);
        end
    end
    [okS, why] = checkSafety(app, rIdx, q);
    if ~okS
        code = 4001;
        if contains(why, 'GIAO THOA'), code = 4002; end
        if contains(why, 'MOI TRUONG'), code = 4003; end
        raiseAlarm(app, code, why);
        st = 'alarm';
        return;
    end
    app.S.qDeg(rIdx, :) = q;
    op.qPrev = q;
    if op.k >= op.nSteps
        st = 'done';
    end
end
