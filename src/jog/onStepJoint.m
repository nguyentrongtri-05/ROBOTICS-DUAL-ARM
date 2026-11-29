function onStepJoint(app, jIdx, dirSign)
    if ~canJog(app), return; end
    dJ = getJogSteps(app);
    qNew = app.S.qDeg(app.S.activeRobot, :);
    qNew(jIdx) = qNew(jIdx) + dirSign * dJ;
    applyJogJoints(app, app.S.activeRobot, qNew);
end
