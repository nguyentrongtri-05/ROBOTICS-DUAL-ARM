function updatePathGraphics(app)
    if ~isfield(app.G, 'hPathR1'), return; end
    hP = [app.G.hPathR1, app.G.hPathR2];
    for r = 1:2
        idx = (app.S.pathRob == r) & ~isnan(app.S.pathPts(:, 1));
        if app.S.showPath && any(idx)
            set(hP(r), 'XData', app.S.pathPts(idx, 1), 'YData', app.S.pathPts(idx, 2), 'ZData', app.S.pathPts(idx, 3));
        else
            set(hP(r), 'XData', nan, 'YData', nan, 'ZData', nan);
        end
    end
    updateCursorMarker(app);
end
