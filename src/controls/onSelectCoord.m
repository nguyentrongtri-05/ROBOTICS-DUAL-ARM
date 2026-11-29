function onSelectCoord(app, modeStr)
    app.S.coordMode = modeStr;
    updateCoordButtons(app);
    showStatus(app, sprintf('[COORD] He toa do Jog: %s', modeStr), 'ok');
    updateAll(app);
end
