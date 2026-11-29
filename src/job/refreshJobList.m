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
    n = numel(app.S.prog.lines);
    if n == 0
        items = {'(Job trong - hay them NOP va END)'};
    else
        items = cell(n, 1);
        for k = 1:n
            items{k} = sprintf('%04d  %s', k - 1, app.S.prog.lines{k});
        end
    end
    app.S.cursor = min(max(app.S.cursor, 1), max(n, 1));
    app.UI.lstJob.String = items;
    app.UI.lstJob.Value = app.S.cursor;
    app.UI.lblJobName.String = ['JOB: ', app.S.jobName];
    if app.S.textMode
        app.UI.edtText.String = app.S.jobLines;
    end
    app.S.ctx = [];
    app.S.stack = {};
    resetTasks(app);
    app.S.cycleSimStart = [];
    computePathPreview(app);
    updatePathGraphics(app);
    refreshVarList(app);
    updateLineEditFromCursor(app);
end
