function ok = waitSeconds(app, t)
    ok = true;
    if ~app.S.running, paceStart(app); end   % dang chay: giu moc dieu nhip cua runProgram
    for k = 1:round(t / app.S.simDt)
        if ~motionOk(app)
            ok = false;
            return;
        end
        simTick(app);
    end
end
