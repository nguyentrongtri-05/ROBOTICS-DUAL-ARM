function onLoadDefaultInform(app, ~, ~)
    if ~canEdit(app), return; end
    syncFromText(app);
    pushJobUndo(app);
    app.S.jobFile = app.jbiFileDefault;
    app.S.jobName = 'LAB_WORKCELL_AUTO';
    setJobLines(app, getDefaultInformProgram(), false);
    showStatus(app, '[INFORM] Da nap chuong trinh mau Phong Thi Nghiem (co the UNDO).', 'ok');
end
