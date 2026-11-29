function onEditJoint(app, jIdx, strVal)
    val = str2double(strVal);
    if ~canJog(app) || isnan(val)
        updateAll(app);
        return;
    end
    qNew = app.S.qDeg(app.S.activeRobot, :);
    qNew(jIdx) = val;
    applyJogJoints(app, app.S.activeRobot, qNew);
end
