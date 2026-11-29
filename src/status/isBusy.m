function b = isBusy(app)
    b = app.S.running || app.S.busy;
end
