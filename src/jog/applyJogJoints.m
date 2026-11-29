function ok = applyJogJoints(app, rIdx, qNew)
    lim = app.S.jointLimitsDeg;
    qC = min(max(qNew, lim(:, 1)'), lim(:, 2)');
    hitIdx = find(abs(qC - qNew) > 1e-9, 1);
    [ok, why] = checkSafety(app, rIdx, qC);
    if ~ok
        showStatus(app, ['[JOG BLOCKED] ', why], 'warn', false);
        updateAll(app);
        return;
    end
    app.S.qDeg(rIdx, :) = qC;
    if ~isempty(hitIdx)
        showStatus(app, sprintf('[SOFT LIMIT] Khop %s cham gioi han [%.0f, %.0f] deg.', ...
            app.S.jointNames{hitIdx}, lim(hitIdx, 1), lim(hitIdx, 2)), 'warn', false);
    else
        showStatus(app, sprintf('[JOG JOINT] R%d -> %s', rIdx, sprintf('%.1f ', qC)), 'ok');
    end
    updateAll(app);
end
