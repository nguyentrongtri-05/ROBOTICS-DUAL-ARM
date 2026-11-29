function onSetHome(app, ~, ~)
    if ~canJog(app), return; end
    rIdx = app.S.activeRobot;
    app.S.homeDeg(rIdx, :) = app.S.qDeg(rIdx, :);
    showStatus(app, sprintf('[HOME] Da luu Home R%d = %s', rIdx, sprintf('%.1f ', app.S.homeDeg(rIdx, :))), 'ok');
end
