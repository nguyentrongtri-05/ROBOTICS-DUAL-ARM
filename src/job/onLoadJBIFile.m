function onLoadJBIFile(app, ~, ~)
    if ~canEdit(app), return; end
    [fName, fPath] = uigetfile({'*.JBI;*.jbi;*.txt', 'Yaskawa INFORM Job (*.JBI)'}, ...
        'Mo file Yaskawa INFORM (.JBI)', app.S.jobDir);
    if isequal(fName, 0), return; end
    lines = readLinesFromFile(fullfile(fPath, fName));
    if isempty(lines)
        showStatus(app, '[ERROR] Khong doc duoc file .JBI (hoac file rong)!', 'err');
        return;
    end
    syncFromText(app);
    pushJobUndo(app);
    app.S.jobDir = fPath;
    app.S.jobFile = fullfile(fPath, fName);
    [~, base] = fileparts(fName);
    app.S.jobName = upper(base);
    setJobLines(app, lines, false);
    showStatus(app, sprintf('[LOADED .JBI] %s - %d dong lenh.', fName, numel(app.S.prog.lines)), 'ok');
    logEvent(app, ['Nap job: ', app.S.jobFile]);
end
