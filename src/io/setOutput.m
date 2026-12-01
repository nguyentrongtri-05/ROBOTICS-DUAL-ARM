function setOutput(app, n, val)
% SETOUTPUT  Dat OT#n cua tu dang chay (S.curCab).
%   OT#9/10 = lien dong sang tu kia (S.xout); OT#7 = den/coi rieng moi tu (S.lamp),
%   S.out(7) = OR cua 2 den (de ve canh 3D).
    if n == 9 || n == 10
        app.S.xout(app.S.curCab, n - 8) = logical(val);
        updateAll(app);
        return;
    end
    if n < 1 || n > 8, return; end
    if n == 7
        app.S.lamp(app.S.curCab) = logical(val);
        val = any(app.S.lamp);
    end
    prev = app.S.out(n);
    app.S.out(n) = logical(val);
    if app.S.out(n) && app.S.running && ~isempty(app.S.lastRun)
        app.S.lastRun.outEverOn(n) = true;
    end
    switch n
        case {1, 2}
            handleGripperLogic(app, n);
        case {5, 8}
            if app.S.out(n) && ~prev
                spawnSample(app, 1 + (n == 8));   % OT#5 cap phoi BT1, OT#8 cap phoi BT2
            end
        case 6
            if app.S.out(6) && ~prev
                startAnalyzer(app);
            end
    end
    updateAll(app);
end
