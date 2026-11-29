function ok = waitSeconds(app, t)
    ok = true;
    paceStart(app);
    for k = 1:round(t / app.S.simDt)
        if ~motionOk(app)
            ok = false;
            return;
        end
        simTick(app);
    end
end
