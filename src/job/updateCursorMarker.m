function updateCursorMarker(app)
    if ~isfield(app.G, 'hCursorPt'), return; end
    c = app.S.cursor;
    if app.S.showPath && c >= 1 && c <= size(app.S.pathPts, 1) && ~isnan(app.S.pathPts(c, 1))
        set(app.G.hCursorPt, 'XData', app.S.pathPts(c, 1), 'YData', app.S.pathPts(c, 2), 'ZData', app.S.pathPts(c, 3));
    else
        set(app.G.hCursorPt, 'XData', nan, 'YData', nan, 'ZData', nan);
    end
end
