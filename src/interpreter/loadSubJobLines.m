function lines = loadSubJobLines(app, name)
    lines = {};
    cands = {fullfile(app.S.jobDir, [name, '.JBI']), fullfile(app.S.jobDir, [name, '.jbi']), ...
             fullfile(app.baseDir, [name, '.JBI']), fullfile(app.baseDir, [name, '.jbi'])};
    for k = 1:numel(cands)
        if isfile(cands{k})
            lines = readLinesFromFile(cands{k});
            return;
        end
    end
    lines = getBuiltinJob(name);
end
