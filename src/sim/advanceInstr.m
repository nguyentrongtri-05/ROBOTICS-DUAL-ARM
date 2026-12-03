function advanceInstr(app)
    % Moi lenh khong chuyen dong ton 4 ms thoi gian mo phong
    app.S.simTime = app.S.simTime + 0.004;
    stepWorld(app, 0.004);
    recordSample(app);
    ranSub = false;
    if ~isempty(app.S.tasks)
        % Job chinh dang chay chuoi lenh khong chuyen dong: cu du 1 nhip thi cho task con chay
        app.S.subAccum = app.S.subAccum + 0.004;
        if app.S.subAccum >= app.S.simDt - 1e-9
            app.S.subAccum = 0;
            runSubTasks(app);
            ranSub = true;
        end
    end
    if isinf(app.S.rtFactor)
        if ranSub, renderAndPace(app); end
        drawnow limitrate;
    else
        % Dieu nhip theo dong ho that (khong pause co dinh: truoc day 4 ms mo phong ton >= 12 ms
        % that -> vong cho phoi chay cham ~3 lan, task nen cua tu kia cham theo)
        renderAndPace(app);
    end
end
