function renderAndPace(app)
    % Ve toi da 30 hinh/s; neu cham hon thoi gian thuc thi bo bot khung hinh
    % (van ve it nhat ~7 hinh/s) de dong ho mo phong bam kip dong ho that.
    wall = toc(app.S.paceTic);
    sinceRender = wall - app.S.lastRenderWall;
    if isinf(app.S.rtFactor)
        doRender = sinceRender >= 1/12;
    else
        behind = wall > (app.S.simTime - app.S.paceSim0) / app.S.rtFactor + 0.02;
        doRender = (~behind && sinceRender >= 1/30) || sinceRender >= 0.15;
    end
    if doRender
        updateAll(app);
        app.S.lastRenderWall = toc(app.S.paceTic);
    end
    if ~isinf(app.S.rtFactor)
        target = (app.S.simTime - app.S.paceSim0) / app.S.rtFactor;
        wall = toc(app.S.paceTic);
        if wall < target - 0.015
            % Chi nhuong CPU khi di truoc >= 15 ms (moi lan pause co chi phi co dinh)
            pause(target - wall);
        elseif wall - target > 0.5
            % May tinh khong theo kip -> dat lai moc (thoi gian mo phong van dung)
            app.S.paceSim0 = app.S.simTime;
            app.S.paceTic = tic;
            app.S.lastRenderWall = 0;
        end
    end
end
