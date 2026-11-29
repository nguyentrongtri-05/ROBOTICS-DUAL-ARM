function name = nextVarName(app, prefix)
    if prefix == 'C'
        ks = keys(app.S.prog.posC);
        fmt = 'C%05d';
    else
        ks = keys(app.S.prog.posP);
        fmt = 'P%03d';
    end
    mx = -1;
    for k = 1:numel(ks)
        mx = max(mx, str2double(ks{k}(2:end)));
    end
    name = sprintf(fmt, mx + 1);
end
