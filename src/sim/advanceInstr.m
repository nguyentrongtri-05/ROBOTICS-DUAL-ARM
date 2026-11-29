function advanceInstr(app)
    % Moi lenh khong chuyen dong ton 4 ms thoi gian mo phong
    app.S.simTime = app.S.simTime + 0.004;
    stepWorld(app, 0.004);
    recordSample(app);
    if ~isempty(app.S.tasks)
        % Job chinh dang chay chuoi lenh khong chuyen dong: cu du 1 nhip thi cho task con chay
        app.S.subAccum = app.S.subAccum + 0.004;
        if app.S.subAccum >= app.S.simDt - 1e-9
            app.S.subAccum = 0;
            runSubTasks(app);
            renderAndPace(app);
        end
    end
    if isinf(app.S.rtFactor)
        drawnow limitrate;
    else
        pause(0.012 / app.S.rtFactor);
    end
end
