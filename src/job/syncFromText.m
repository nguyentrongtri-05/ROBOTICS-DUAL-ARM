function syncFromText(app)
    if ~app.S.textMode, return; end
    newLines = cellstr(app.UI.edtText.String);
    newLines = newLines(:);
    if ~isequal(newLines, app.S.jobLines)
        pushJobUndo(app);
        app.S.jobLines = newLines;
        refreshJobList(app);
    end
end
