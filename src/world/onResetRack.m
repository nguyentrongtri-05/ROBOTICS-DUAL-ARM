function onResetRack(app, ~, ~)
    if isBusy(app), return; end
    for r = 1:2
        if rackHeldBy(app, r) > 0
            app.S.out(r) = false;   % nha van hut dang giu khay cu
        end
    end
    resetRack(app);
    showStatus(app, '[LAB RACK] Da dat 4 khay moi (0/6): A1 / B1 tai tram xep, A2 / B2 tai cua ra - 2 ngan keo May PT mo.', 'ok');
    updateAll(app);
end
