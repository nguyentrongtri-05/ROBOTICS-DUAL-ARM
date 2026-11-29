function setOutput(app, n, val)
    if n < 1 || n > 8, return; end
    prev = app.S.out(n);
    app.S.out(n) = logical(val);
    if app.S.out(n) && app.S.running && ~isempty(app.S.lastRun)
        app.S.lastRun.outEverOn(n) = true;
    end
    switch n
        case {1, 2}
            handleGripperLogic(app, n);
        case 5
            if app.S.out(5) && ~prev
                spawnSample(app);
            end
        case 6
            if app.S.out(6) && ~prev
                startAnalyzer(app);
            end
    end
    updateAll(app);
end
