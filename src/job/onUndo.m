function onUndo(app, ~, ~)
    if ~canEdit(app), return; end
    syncFromText(app);
    if isempty(app.S.undo)
        showStatus(app, '[UNDO] Khong con thao tac de hoan tac.', 'warn', false);
        return;
    end
    app.S.jobLines = app.S.undo{end};
    app.S.undo(end) = [];
    refreshJobList(app);
    showStatus(app, sprintf('[UNDO] Da hoan tac (con %d buoc).', numel(app.S.undo)), 'ok');
end
