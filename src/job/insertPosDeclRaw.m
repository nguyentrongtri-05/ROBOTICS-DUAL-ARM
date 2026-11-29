function insertPosDeclRaw(app, declLine)
    instIdx = find(strcmpi(strtrim(app.S.jobLines), '//INST'), 1);
    if isempty(instIdx)
        if ~isempty(app.S.prog.rawIdx)
            instIdx = app.S.prog.rawIdx(1);
        else
            instIdx = numel(app.S.jobLines) + 1;
        end
    end
    app.S.jobLines = [app.S.jobLines(1:instIdx-1); {declLine}; app.S.jobLines(instIdx:end)];
    app.S.prog = compileJob(app.S.jobLines);
end
