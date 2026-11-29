function moved = stepWorld(app, dt)
    % Bang tai chay voi van toc S.convSpeed (m/s) trong khoang thoi gian dt (s)
    moved = false;
    if app.S.eStop, return; end
    moved = stepAnalyzer(app, dt);
    if app.S.out(3) && strcmp(app.S.sampleState, 'conv1') && app.S.samplePos(2) < app.S.conv1StopY
        app.S.samplePos(2) = min(app.S.samplePos(2) + app.S.convSpeed * dt, app.S.conv1StopY);
        moved = true;
    end
    if app.S.out(4) && strcmp(app.S.sampleState, 'conv2') && app.S.samplePos(1) < app.S.conv2StopX
        x0 = app.S.samplePos(1);
        app.S.samplePos(1) = min(x0 + app.S.convSpeed * dt, app.S.conv2StopX);
        if x0 < app.S.scanX && app.S.samplePos(1) >= app.S.scanX && ~app.S.scan.done
            scanSample(app);    % mau di qua cong quet ma vach
        end
        moved = true;
    end
end
