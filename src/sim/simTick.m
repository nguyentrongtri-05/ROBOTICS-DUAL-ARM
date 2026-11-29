function simTick(app)
    app.S.simTime = app.S.simTime + app.S.simDt;
    app.S.subAccum = 0;
    runSubTasks(app);     % task con PSTART chay cung nhip
    stepWorld(app, app.S.simDt);
    recordSample(app);
    renderAndPace(app);
end
