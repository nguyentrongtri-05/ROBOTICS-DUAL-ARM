function onWorldTick(app, ~, ~)
    try
        if isempty(app.fig) || ~isvalid(app.fig), return; end
        if app.S.running || app.S.busy
            % Khi robot chay, the gioi duoc buoc theo dong ho mo phong trong vong lap
            app.S.lastWorldTic = tic;
            return;
        end
        dt = min(toc(app.S.lastWorldTic), 0.5);
        app.S.lastWorldTic = tic;
        if stepWorld(app, dt)
            updateAll(app);
        end
    catch
    end
end
