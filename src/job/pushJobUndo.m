function pushJobUndo(app)
    app.S.undo{end+1} = app.S.jobLines;
    if numel(app.S.undo) > 40
        app.S.undo(1) = [];
    end
end
