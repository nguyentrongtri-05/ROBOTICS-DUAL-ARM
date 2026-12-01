function onToggleOutputBtn(app, n)
    if isBusy(app)
        showStatus(app, '[BUSY] Khong bat/tat I/O bang tay khi dang chay.', 'warn', false);
        return;
    end
    if ~strcmp(app.S.mode, 'TEACH')
        showStatus(app, '[PLAY MODE] Chi bat/tat OT# bang tay trong TEACH.', 'warn', false);
        return;
    end
    if app.S.eStop
        showStatus(app, '[E-STOP] Khong the dieu khien I/O.', 'err', false);
        return;
    end
    if ~ioWired('OT', n, app.S.viewCab)
        showStatus(app, sprintf('[I/O] OT#(%d) noi vao TU %d - chuyen sang TP TU %d de bat/tat.', n, 3 - app.S.viewCab, 3 - app.S.viewCab), 'warn', false);
        return;
    end
    names = getOutputNames();
    app.S.curCab = app.S.viewCab;
    setOutput(app, n, ~getOutput(app, n));
    if n == 5 && app.S.out(5)
        setOutput(app, 5, false);   % OT#5 la xung cap phoi
    end
    if n ~= 1 && n ~= 2
        showStatus(app, sprintf('[DOUT] TU %d OT#(%d) %s = %s', app.S.viewCab, n, names{n}, onOff(getOutput(app, n))), 'ok');
    end
end
