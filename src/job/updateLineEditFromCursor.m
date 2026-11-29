function updateLineEditFromCursor(app)
    % Chi tu dien dong tai con tro neu nguoi dung chua go / chon mau lenh rieng
    if ~isempty(app.S.prog.lines) && app.S.cursor <= numel(app.S.prog.lines)
        cur = strtrim(char(app.UI.edtLine.String));
        if isempty(cur) || strcmp(cur, app.S.lineEditAuto)
            app.UI.edtLine.String = app.S.prog.lines{app.S.cursor};
            app.S.lineEditAuto = app.S.prog.lines{app.S.cursor};
        end
    end
    updateCursorMarker(app);
end
