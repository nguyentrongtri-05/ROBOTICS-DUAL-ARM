function v = getVar(app, name)
    v = NaN;
    idx = str2double(name(2:end)) + 1;
    if isnan(idx) || idx < 1 || idx > 100, return; end
    switch upper(name(1))
        case 'I', v = app.S.regI(idx);
        case 'B', v = app.S.regB(idx);
        case 'R', v = app.S.regR(idx);
    end
end
