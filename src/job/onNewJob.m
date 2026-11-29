function onNewJob(app, ~, ~)
    if ~canEdit(app), return; end
    answer = inputdlg('Ten JOB moi (A-Z, 0-9, _):', 'NEW JOB', 1, {'NEW_JOB'});
    if isempty(answer) || isempty(strtrim(answer{1})), return; end
    name = upper(regexprep(strtrim(answer{1}), '[^\w]', '_'));
    syncFromText(app);
    pushJobUndo(app);
    lines = {'/JOB'; ['//NAME ', name]; '//POS'; '//INST'; ...
        ['///DATE ', char(datetime('now', 'Format', 'yyyy/MM/dd HH:mm'))]; 'NOP'; 'END'};
    app.S.jobFile = fullfile(app.S.jobDir, [name, '.JBI']);
    app.S.jobName = name;
    setJobLines(app, lines, false);
    showStatus(app, ['[NEW JOB] Da tao job moi: ', name], 'ok');
end
