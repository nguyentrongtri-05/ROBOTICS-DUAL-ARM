function onCartesianJog(app, axisIdx, dirSign, scale)
% scale: so buoc jog trong 1 lan (giu nut: ti le thoi gian da troi qua - jogHoldTick); mac dinh 1
    if nargin < 4, scale = 1; end
    if strcmp(app.S.coordMode, 'JOINT')
        onStepJoint(app, axisIdx, dirSign, scale);
        return;
    end
    if ~canJog(app), return; end
    rIdx = app.S.activeRobot;
    [~, T_tcp] = fkR(app, rIdx, app.S.qDeg(rIdx, :));
    [~, dL, dR] = getJogSteps(app);
    dL = dL * scale;
    dR = dR * scale;
    dPos = [0; 0; 0];
    dRot = [0; 0; 0];
    if axisIdx <= 3
        dPos(axisIdx) = dirSign * dL;
    else
        dRot(axisIdx - 3) = dirSign * dR;
    end
    dRm = rpy2rotm_local(dRot(1), dRot(2), dRot(3));
    T_target = T_tcp;
    switch app.S.coordMode
        case 'WORLD'
            T_target(1:3, 4) = T_tcp(1:3, 4) + dPos;
            T_target(1:3, 1:3) = dRm * T_tcp(1:3, 1:3);
        case 'TOOL'
            T_delta = eye(4);
            T_delta(1:3, 1:3) = dRm;
            T_delta(1:3, 4) = dPos;
            T_target = T_tcp * T_delta;
        case 'USER1'
            Ru = app.S.T_world_user1(1:3, 1:3);
            T_target(1:3, 4) = T_tcp(1:3, 4) + Ru * dPos;
            T_target(1:3, 1:3) = (Ru * dRm * Ru') * T_tcp(1:3, 1:3);
    end
    [qSol, ok] = ikR(app, rIdx, T_target, app.S.qDeg(rIdx, :));
    if ~ok
        showStatus(app, '[IK WARNING] Diem jog vuot tam voi (~350 mm) hoac gioi han khop!', 'warn', false);
        return;
    end
    if max(abs(qSol - app.S.qDeg(rIdx, :))) > 25
        showStatus(app, '[SINGULARITY] Gan diem ky di - doi tu the bang JOINT roi jog tiep.', 'warn', false);
        return;
    end
    [okS, why] = checkSafety(app, rIdx, qSol);
    if ~okS
        showStatus(app, ['[JOG BLOCKED] ', why], 'warn', false);
        return;
    end
    app.S.qDeg(rIdx, :) = qSol;
    showStatus(app, sprintf('[JOG %s] R%d -> (%.1f, %.1f, %.1f) mm', app.S.coordMode, rIdx, ...
        T_target(1,4)*1000, T_target(2,4)*1000, T_target(3,4)*1000), 'ok');
    updateAll(app);
end
