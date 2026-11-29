function onResetRack(app, ~, ~)
    if isBusy(app), return; end
    if rackHeldBy(app) > 0
        app.S.out(rackHeldBy(app)) = false;   % nha van hut dang giu khay cu
    end
    resetRack(app);
    showStatus(app, '[LAB RACK] Da dat khay moi (0/6) tai tram - IN#6 "Khay trong" = ON, ngan keo May PT mo.', 'ok');
    updateAll(app);
end
