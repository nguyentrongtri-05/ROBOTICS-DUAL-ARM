function setOutput(app, n, val)
% SETOUTPUT  Dat OT#n cua tu dang chay (S.curCab).
%   OT#9/10 = lien dong sang tu kia (S.xout); OT#7 = den/coi rieng moi tu (S.lamp),
%   S.out(7) = OR cua 2 den (de ve canh 3D).
    if n == 9 || n == 10
        app.S.xout(app.S.curCab, n - 8) = logical(val);
        requestRedraw(app);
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
        case 5
            if app.S.out(5) && ~prev
                if app.S.lotFed >= app.S.prod.lotSize
                    app.S.lotFed = 0;   % lo truoc da cap du -> bat dau lo moi
                    logEvent(app, sprintf('Bat dau lo moi: %d phoi, nhip cap %.2f s', ...
                        app.S.prod.lotSize, app.S.prod.feedPeriod));
                end
                spawnSample(app);        % suon len: cap ngay 1 phoi; giu ON: cap tu dong (stepWorld)
                app.S.feedT = 0;
            end
        case {6, 8}
            if app.S.out(n) && ~prev
                startAnalyzer(app, 1 + (n == 8));   % OT#6 dau vao 1 (TU 1), OT#8 dau vao 2 (TU 2)
            end
    end
    requestRedraw(app);
end
