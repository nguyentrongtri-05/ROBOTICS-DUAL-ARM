function v = getInput(app, n)
    if n < 1 || n > numel(app.S.inForce)
        v = false;
    elseif n == 1 && app.S.fault.in1Stuck
        v = false;      % Loi gia lap (bai thi nghiem 4): cam bien IN#1 hong, luon OFF
    elseif ~isnan(app.S.inForce(n))
        v = app.S.inForce(n) > 0;
    else
        v = getInputRaw(app, n);
    end
end

function v = getInputRaw(app, n)
    switch n
        case 1, v = strcmp(app.S.sampleState, 'conv1') && abs(app.S.samplePos(2) - app.S.conv1StopY) < 0.0005;   % phoi da ti vao chan
        case 2, v = app.S.out(1) && (strcmp(app.S.sampleState, 'r1_grip') || rackHeldBy(app) == 1);
        case 3, v = app.S.out(2) && (strcmp(app.S.sampleState, 'r2_grip') || rackHeldBy(app) == 2);
        case 4, v = strcmp(app.S.sampleState, 'rotary');
        case 5, v = strcmp(app.S.sampleState, 'conv2') && abs(app.S.samplePos(1) - app.S.conv2StopX) < 0.0005;
        case 6, v = strcmp(app.S.rack.state, 'station') && ~any(app.S.rackSlots);   % khay rong nam tai tram
        case 7, v = app.S.doorClosed;
        case 8, v = app.S.analyzerReady && strcmp(app.S.an.state, 'open');   % san sang & ngan keo dang mo
        case 9, v = app.S.scan.done && app.S.scan.ok;   % tram quet: nhan ma vach doc OK (chot toi khi cap phoi moi)
        otherwise, v = false;
    end
end
