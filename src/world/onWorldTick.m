function onWorldTick(app, ~, ~)
    try
        if isempty(app.fig) || ~isvalid(app.fig), return; end
        if ~isempty(app.S.jogHold)
            jogHoldTick(app);     % dang giu nut jog
        end
        if app.S.running || app.S.busy || app.S.inCell || app.S.inSubTick
            % Khi robot chay, the gioi duoc buoc theo dong ho mo phong trong vong lap.
            % inCell / inSubTick: timer chen vao giua 1 buoc cell (drawnow trong updateAll)
            % -> khong buoc chong (the gioi chay ma robot dung yen)
            app.S.lastWorldTic = tic;
            return;
        end
        if cabRunning(app, 0)
            % Tu dang hien dung, tu khac dang chay nen: buoc mo phong theo dong ho
            try
                cellTick(app);
            catch ME
                for cab = 1:2, holdCabTask(app, cab, ''); end
                showStatus(app, ['[LOI MO PHONG] ', ME.message], 'err');
            end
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
