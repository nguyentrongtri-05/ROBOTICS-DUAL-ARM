function onScroll(app, ~, evt)
    if ~isOverAxes(app), return; end
    camzoom(app.ax, 1.12 ^ (-evt.VerticalScrollCount));
end
