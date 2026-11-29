function onSimSpeed(app, src, ~)
    vals = [1 2 5 Inf];
    app.S.rtFactor = vals(src.Value);
    showStatus(app, sprintf('[SIM] Toc do mo phong: %s (thoi gian chu ky van tinh theo dong ho mo phong).', ...
        src.String{src.Value}), 'ok');
end
