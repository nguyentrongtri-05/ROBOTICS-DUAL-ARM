function doInsertLines(app, newLines)
    pos = getInsertPos(app);
    app.S.jobLines = [app.S.jobLines(1:pos-1); newLines(:); app.S.jobLines(pos:end)];
    lastRaw = pos + numel(newLines) - 1;
    refreshJobList(app);
    k = find(app.S.prog.rawIdx == lastRaw, 1);
    if ~isempty(k)
        setCursor(app, k);
    end
end
