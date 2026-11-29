function simTick(app)
    app.S.simTime = app.S.simTime + app.S.simDt;
    stepWorld(app, app.S.simDt);
    recordSample(app);
    renderAndPace(app);
end
