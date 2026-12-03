function onStepJoint(app, jIdx, dirSign, scale)
% scale: so buoc jog trong 1 lan (giu nut: ti le thoi gian da troi qua - jogHoldTick); mac dinh 1
    if nargin < 4, scale = 1; end
    if ~canJog(app), return; end
    dJ = getJogSteps(app);
    qNew = app.S.qDeg(app.S.activeRobot, :);
    qNew(jIdx) = qNew(jIdx) + dirSign * dJ * scale;
    applyJogJoints(app, app.S.activeRobot, qNew);
end
