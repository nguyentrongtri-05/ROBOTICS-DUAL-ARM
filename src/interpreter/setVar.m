function ok = setVar(app, name, v)
    ok = false;
    idx = str2double(name(2:end)) + 1;
    if isnan(idx) || idx < 1 || idx > 100 || isnan(v), return; end
    switch upper(name(1))
        case 'I', app.S.regI(idx) = round(max(min(v, 32767), -32768));
        case 'B', app.S.regB(idx) = round(max(min(v, 255), 0));
        case 'R', app.S.regR(idx) = v;
        otherwise, return;
    end
    ok = true;
end
