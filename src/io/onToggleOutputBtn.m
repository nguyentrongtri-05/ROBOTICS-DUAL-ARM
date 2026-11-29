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
    names = getOutputNames();
    setOutput(app, n, ~app.S.out(n));
    if n == 5 && app.S.out(5)
        setOutput(app, 5, false);   % OT#5 la xung cap phoi
    end
    if n ~= 1 && n ~= 2
        showStatus(app, sprintf('[DOUT] OT#(%d) %s = %s', n, names{n}, onOff(app.S.out(n))), 'ok');
    end
end
