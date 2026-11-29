function pos = getInsertPos(app)
    n = numel(app.S.prog.lines);
    if n == 0
        pos = numel(app.S.jobLines) + 1;
        return;
    end
    c = min(max(app.S.cursor, 1), n);
    if strcmpi(app.S.prog.lines{c}, 'END')
        pos = app.S.prog.rawIdx(c);
    else
        pos = app.S.prog.rawIdx(c) + 1;
    end
end
