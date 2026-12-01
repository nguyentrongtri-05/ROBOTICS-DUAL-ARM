function forceInput(app, n, v)
% FORCEINPUT  FORCE IN#n (v = true/false, NaN/[] = tu dong). IN#10/11 force tren tu dang hien.
    if n == 10 || n == 11
        if isempty(v) || (isnumeric(v) && isnan(v))
            app.S.inForceX(app.S.viewCab, n - 9) = NaN;
        else
            app.S.inForceX(app.S.viewCab, n - 9) = double(logical(v));
        end
        updateAll(app);
        return;
    end
    if n < 1 || n > numel(app.S.inForce), return; end
    if isempty(v) || (isnumeric(v) && isnan(v))
        app.S.inForce(n) = NaN;
    else
        app.S.inForce(n) = double(logical(v));
    end
    updateAll(app);
end
