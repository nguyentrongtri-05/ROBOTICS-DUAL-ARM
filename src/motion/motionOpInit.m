function op = motionOpInit(app, rIdx, qGoal, linType, T, arcMid, untilCond)
% MOTIONOPINIT  Chuan bi mot chuyen dong noi suy (MOVJ/MOVL/MOVC) de chay tung buoc.
%   op dung chung cho ca kieu chay chan (moveRobot) va task con PSTART (motionOpStep).
    q0 = app.S.qDeg(rIdx, :);
    [~, T0] = fkR(app, rIdx, q0);
    [~, T1] = fkR(app, rIdx, qGoal);
    op.type = 'move';
    op.rIdx = rIdx;
    op.q0 = q0;
    op.qGoal = qGoal;
    op.linType = linType;
    op.p0 = T0(1:3, 4);
    op.p1 = T1(1:3, 4);
    op.R0 = T0(1:3, 1:3);
    op.wRot = rotm2axangVec_local(op.R0' * T1(1:3, 1:3));
    op.arcFcn = [];
    if ~isempty(arcMid)
        op.arcFcn = makeArc3(op.p0, arcMid, op.p1);
    end
    op.qPrev = q0;
    op.nSteps = max(1, ceil(T / app.S.simDt - 1e-9));
    op.k = 0;
    op.untilCond = untilCond;
end
