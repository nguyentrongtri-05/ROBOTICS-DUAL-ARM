function onToggleDoor(app, ~, ~)
    app.S.doorClosed = ~app.S.doorClosed;
    if app.S.doorClosed
        showStatus(app, '[SAFETY] Cua an toan DA DONG (IN#7 = ON).', 'ok');
    else
        showStatus(app, '[SAFETY] Cua an toan MO (IN#7 = OFF) - khong the chay PLAY!', 'warn');
    end
    updateAll(app);
end
