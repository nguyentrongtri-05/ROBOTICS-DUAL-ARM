function setJobLines(app, lines, resetUndo)
    app.S.jobLines = cellstr(lines);
    app.S.jobLines = app.S.jobLines(:);
    if resetUndo
        app.S.undo = {};
    end
    app.S.cursor = 1;
    refreshJobList(app);
end
