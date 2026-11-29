function onGoHome(app, ~, ~)
    if ~canJog(app), return; end
    rIdx = app.S.activeRobot;
    res = runTeachMove(app, rIdx, app.S.homeDeg(rIdx, :), 'MOVJ', 50);
    if strcmp(res, 'next')
        showStatus(app, sprintf('[HOME] R%d da ve vi tri Home.', rIdx), 'ok');
    end
end
