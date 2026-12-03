function onMouseUp(app, ~, ~)
    stopJogHold(app);
    if app.S.orbitOn
        app.S.orbitOn = false;
        refreshLight(app);
    end
end
