function forceInput(app, n, v)
    if n < 1 || n > numel(app.S.inForce), return; end
    if isempty(v) || (isnumeric(v) && isnan(v))
        app.S.inForce(n) = NaN;
    else
        app.S.inForce(n) = double(logical(v));
    end
    updateAll(app);
end
