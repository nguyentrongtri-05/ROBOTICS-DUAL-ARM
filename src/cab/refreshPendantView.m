function refreshPendantView(app)
% REFRESHPENDANTVIEW  Ve lai Teach Pendant theo tu dang hien (sau switchPendant):
%   tieu de, che do, OVR, toc do, chu ky, he toa do, danh sach job, bien, I/O.
    cab = app.S.viewCab;
    app.UI.popRobot.Value = cab;
    app.UI.pTP.Title = sprintf('  TEACH PENDANT TU %d - YRC1000micro (%s) | INFORM III  ', cab, cabRobotText(cab));
    updateModeButtons(app);
    setOverride(app, app.S.ovrPct);
    app.UI.popSpeed.Value = app.S.spdLevel;
    setCycleMode(app, app.S.cycleMode);
    updateCoordButtons(app);
    refreshJobView(app);
    computePathPreview(app);
    updatePathGraphics(app);
    refreshVarList(app);
    refreshRegList(app, true);
    updateLineEditFromCursor(app);
    app.S.ioCache = [];
    app.S.subLine = '-';
    updateTaskLabel(app);
    updateAll(app);
end
