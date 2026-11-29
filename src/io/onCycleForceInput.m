function onCycleForceInput(app, n)
    if isnan(app.S.inForce(n))
        app.S.inForce(n) = 1;  msg = 'FORCE ON';
    elseif app.S.inForce(n) > 0
        app.S.inForce(n) = 0;  msg = 'FORCE OFF';
    else
        app.S.inForce(n) = NaN; msg = 'tu dong (cam bien)';
    end
    showStatus(app, sprintf('[FORCE] IN#(%d) -> %s', n, msg), 'warn');
    updateAll(app);
end
