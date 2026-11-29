function onInstrHelp(app, ~, ~)
% ONINSTRHELP  Nut "?" trong tab JOB INFORM: mo tra cuu cua lenh dang go
%   (hoac dong tai con tro neu o soan lenh trong).
    txt = strtrim(app.UI.edtLine.String);
    if isempty(txt) && ~isempty(app.S.prog.lines)
        txt = app.S.prog.lines{min(max(app.S.cursor, 1), numel(app.S.prog.lines))};
    end
    T = getHelpTopics();
    kInstr = findInstrHelp(txt);
    idx = find([T.instr] == kInstr & kInstr > 0, 1);
    if isempty(idx)
        idx = find(startsWith({T.title}, '====='), 1);
        if ~isempty(strtrim(txt))
            showStatus(app, sprintf('[HUONG DAN] Khong nhan ra lenh "%s" - xem danh sach lenh.', strtrim(txt)), 'warn', false);
        end
    else
        showStatus(app, ['[HUONG DAN] Lenh ', strtrim(T(idx).title)], 'ok');
    end
    showHelpTopic(app, idx, true);
end
