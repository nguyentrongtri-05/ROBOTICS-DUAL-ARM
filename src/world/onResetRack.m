function onResetRack(app, ~, ~)
    if isBusy(app), return; end
    for r = 1:2
        if rackHeldBy(app, r) > 0
            app.S.out(r) = false;   % nha van hut dang giu khay cu
        end
    end
    resetRack(app);
    showStatus(app, '[LAB RACK] Da dat 2 khay moi (0/6): khay A tai tram nap, khay B tai tram B - ngan keo May PT mo.', 'ok');
    updateAll(app);
end
