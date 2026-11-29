function onMouseDown(app, ~, ~)
    if ~isOverAxes(app), return; end
    selType = get(app.fig, 'SelectionType');
    if strcmp(selType, 'open')
        app.S.orbitOn = false;
        setView3D(app, [-38 26]);
    elseif strcmp(selType, 'normal')
        app.S.orbitOn = true;
        app.S.orbitP0 = mousePixel(app);
        [az, el] = view(app.ax);
        app.S.orbitV0 = [az, el];
    end
end
