function refreshJobList(app)
    app.S.prog = compileJob(app.S.jobLines);
    if ~isempty(app.S.prog.name)
        app.S.jobName = app.S.prog.name;
    end
    app.S.posVarsP = containers.Map('KeyType', 'char', 'ValueType', 'any');
    kP = keys(app.S.prog.posP);
    for k = 1:numel(kP)
        app.S.posVarsP(kP{k}) = app.S.prog.posP(kP{k});
    end
    refreshJobView(app);
    app.S.ctx = [];
    app.S.stack = {};
    resetTasks(app);
    app.S.cycleSimStart = [];
    computePathPreview(app);
    updatePathGraphics(app);
    refreshVarList(app);
    updateLineEditFromCursor(app);
end
