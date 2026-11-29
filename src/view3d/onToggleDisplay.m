function onToggleDisplay(app, ~, ~)
    app.S.showSafetyGlass = logical(app.UI.chkGlass.Value);
    app.S.showFrames = logical(app.UI.chkFrames.Value);
    app.S.showPath = logical(app.UI.chkPath.Value);
    app.S.showZone = logical(app.UI.chkZone.Value);
    updatePathGraphics(app);
    updateAll(app);
end
