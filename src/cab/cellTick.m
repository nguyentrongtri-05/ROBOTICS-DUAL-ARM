function cellTick(app)
% CELLTICK  Goi tu bo dinh thoi the gioi (onWorldTick) khi tu dang hien dung ma tu khac
%   dang chay nen: chay so buoc cellStep tuong ung thoi gian thuc x he so toc do mo phong
%   (toi da ~40 ms tinh toan moi lan goi de giao dien van muot), roi ve lai.
    wall = min(toc(app.S.lastWorldTic), 0.25);
    app.S.lastWorldTic = tic;
    t0 = tic;
    if isinf(app.S.rtFactor)
        nMax = inf;
    else
        app.S.cellAccum = app.S.cellAccum + wall * app.S.rtFactor;
        nMax = floor(app.S.cellAccum / app.S.simDt + 1e-9);
        app.S.cellAccum = app.S.cellAccum - nMax * app.S.simDt;
    end
    n = 0;
    app.S.inCell = true;
    try
        while n < nMax && toc(t0) < 0.04
            if ~cabRunning(app, 0), break; end
            cellStep(app);
            n = n + 1;
        end
    catch ME
        app.S.inCell = false;
        rethrow(ME);
    end
    app.S.inCell = false;
    updateAll(app);
end
