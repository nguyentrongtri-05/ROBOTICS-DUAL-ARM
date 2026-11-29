function onSaveJBIFile(app, ~, ~)
    syncFromText(app);
    [fName, fPath] = uiputfile({'*.JBI;*.jbi', 'Yaskawa INFORM Job (*.JBI)'}, ...
        'Luu file Yaskawa INFORM (.JBI)', fullfile(app.S.jobDir, [app.S.jobName, '.JBI']));
    if isequal(fName, 0), return; end
    [~, base] = fileparts(fName);
    nameIdx = find(startsWith(upper(strtrim(app.S.jobLines)), '//NAME'), 1);
    if ~isempty(nameIdx)
        app.S.jobLines{nameIdx} = ['//NAME ', upper(base)];
    end
    writeLinesToFile(fullfile(fPath, fName), app.S.jobLines);
    app.S.jobDir = fPath;
    app.S.jobFile = fullfile(fPath, fName);
    refreshJobList(app);
    showStatus(app, ['[SAVED .JBI] Da luu: ', app.S.jobFile], 'ok');
    logEvent(app, ['Luu job: ', app.S.jobFile]);
end
