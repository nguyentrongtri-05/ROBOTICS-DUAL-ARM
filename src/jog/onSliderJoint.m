function onSliderJoint(app, jIdx, val)
    if ~canJog(app)
        updateAll(app);
        return;
    end
    qNew = app.S.qDeg(app.S.activeRobot, :);
    qNew(jIdx) = val;
    applyJogJoints(app, app.S.activeRobot, qNew);
end
