function onMouseMove(app, ~, ~)
    if ~app.S.orbitOn, return; end
    d = mousePixel(app) - app.S.orbitP0;
    az = app.S.orbitV0(1) - 0.45 * d(1);
    el = max(min(app.S.orbitV0(2) - 0.45 * d(2), 89), -89);
    view(app.ax, az, el);
    updateEnvCulling(app.ax, app.G);
end
