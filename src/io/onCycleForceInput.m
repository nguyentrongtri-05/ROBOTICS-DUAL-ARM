function onCycleForceInput(app, n)
% ONCYCLEFORCEINPUT  Nut IN#n tren tab I/O: tu dong -> FORCE ON -> FORCE OFF -> tu dong.
    if ~ioWired('IN', n, app.S.viewCab)
        showStatus(app, sprintf('[I/O] IN#(%d) noi vao TU %d, khong phai TU %d dang hien.', n, 3 - app.S.viewCab, app.S.viewCab), 'warn', false);
        return;
    end
    if n == 10 || n == 11
        f = app.S.inForceX(app.S.viewCab, n - 9);
    else
        f = app.S.inForce(n);
    end
    if isnan(f)
        f = 1;  msg = 'FORCE ON';
    elseif f > 0
        f = 0;  msg = 'FORCE OFF';
    else
        f = NaN; msg = 'tu dong (cam bien)';
    end
    forceInput(app, n, f);
    showStatus(app, sprintf('[FORCE] TU %d IN#(%d) -> %s', app.S.viewCab, n, msg), 'warn');
end
