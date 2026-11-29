function onTeachUFPoint(app, k)
    if ~canJog(app), return; end
    [~, T_tcp] = fkR(app, app.S.activeRobot, app.S.qDeg(app.S.activeRobot, :));
    app.S.ufTeachPts(k, :) = T_tcp(1:3, 4)' * 1000;
    names = {'ORG', 'XX', 'XY'};
    parts = cell(1, 3);
    for m = 1:3
        if any(isnan(app.S.ufTeachPts(m, :)))
            parts{m} = sprintf('%s: ---', names{m});
        else
            parts{m} = sprintf('%s:(%.0f,%.0f,%.0f)', names{m}, app.S.ufTeachPts(m, :));
        end
    end
    app.UI.lblUFPts.String = strjoin(parts, '  ');
    showStatus(app, sprintf('[USER FRAME] Da day diem %s.', names{k}), 'ok');
end
