function onHomeAll(app, ~, ~)
    if ~canJog(app), return; end
    for r = 1:2
        res = runTeachMove(app, r, app.S.homeDeg(r, :), 'MOVJ', 50);
        if ~strcmp(res, 'next'), return; end
    end
    showStatus(app, '[HOME] Ca 2 robot da ve Home.', 'ok');
end
