function advanceInstr(app)
    % Moi lenh khong chuyen dong ton 4 ms thoi gian mo phong
    app.S.simTime = app.S.simTime + 0.004;
    stepWorld(app, 0.004);
    recordSample(app);
    if isinf(app.S.rtFactor)
        drawnow limitrate;
    else
        pause(0.012 / app.S.rtFactor);
    end
end
