function updateExecLabel(app, tag)
    n = numel(app.S.prog.lines);
    if n == 0
        app.UI.lblExecLine.String = 'LINE [----]: (job trong)';
        return;
    end
    c = min(app.S.cursor, n);
    app.UI.lblExecLine.String = sprintf('%s [%04d/%04d]: %s', tag, c - 1, n - 1, app.S.prog.lines{c});
end
