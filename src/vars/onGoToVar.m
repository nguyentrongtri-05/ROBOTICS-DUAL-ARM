function onGoToVar(app, mtype)
    if ~canJog(app), return; end
    [name, val] = selectedVar(app);
    if isempty(name)
        showStatus(app, '[BIEN] Chon mot bien vi tri trong danh sach.', 'warn', false);
        return;
    end
    rIdx = app.S.activeRobot;
    if name(1) == 'C'
        qGoal = val;
    else
        [qGoal, ok] = ikR(app, rIdx, poseFromVals(app, val, false), app.S.qDeg(rIdx, :));
        if ~ok
            showStatus(app, sprintf('[BIEN] %s ngoai tam voi cua R%d!', name, rIdx), 'warn', false);
            return;
        end
    end
    if strcmp(mtype, 'MOVJ')
        res = runTeachMove(app, rIdx, qGoal, 'MOVJ', 50);
    else
        res = runTeachMove(app, rIdx, qGoal, 'MOVL', 150);
    end
    if strcmp(res, 'next')
        showStatus(app, sprintf('[GO TO] R%d da toi %s (%s).', rIdx, name, mtype), 'ok');
    end
end
