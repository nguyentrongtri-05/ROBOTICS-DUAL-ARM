function v = getInput(app, n)
% GETINPUT  Trang thai IN#n nhin tu tu dang chay (S.curCab).
%   IN#10/11 = OT#9/10 cua tu kia (day lien dong), co the FORCE rieng (S.inForceX).
    if n == 10 || n == 11
        f = app.S.inForceX(app.S.curCab, n - 9);
        if ~isnan(f)
            v = f > 0;
        else
            v = app.S.xout(3 - app.S.curCab, n - 9);
        end
    elseif n < 1 || n > numel(app.S.inForce)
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
        case 1, v = anyAt(app, 'conv1', 2, app.S.conv1StopY);   % phoi da ti vao chan cuoi BT1
        case 2, v = app.S.out(1) && (sampleHeldBy(app, 1) > 0 || rackHeldBy(app) == 1);
        case 3, v = app.S.out(2) && (sampleHeldBy(app, 2) > 0 || rackHeldBy(app) == 2);
        case 4, v = any(strcmp({app.S.smp.state}, 'rotary'));
        case 5, v = anyAt(app, 'conv2', 1, app.S.conv2StopX);   % phoi toi cuoi BT2
        case 6, v = strcmp(app.S.rack.state, 'station') && ~any(app.S.rackSlots);   % khay rong nam tai tram
        case 7, v = app.S.doorClosed;
        case 8, v = app.S.analyzerReady && strcmp(app.S.an.state, 'open');   % san sang & ngan keo dang mo
        case 9, v = scanAtStop(app);   % tram quet: nhan ma vach doc OK
        otherwise, v = false;
    end
end

function v = scanAtStop(app)
    % Co mau o chan cuoi BT2 (IN#5): ket qua quet cua chinh mau do (BT2 co the xep hang nhieu mau).
    % Cuoi BT2 trong: ket qua lan quet gan nhat (vd mau R2 vua gap len).
    for k = find(strcmp({app.S.smp.state}, 'conv2'))
        if abs(app.S.smp(k).pos(1) - app.S.conv2StopX) < 0.0005
            v = app.S.smp(k).scanned && app.S.smp(k).good;
            return;
        end
    end
    v = app.S.scan.done && app.S.scan.ok;
end

function v = anyAt(app, state, axisIdx, stopVal)
    v = false;
    for k = find(strcmp({app.S.smp.state}, state))
        if abs(app.S.smp(k).pos(axisIdx) - stopVal) < 0.0005
            v = true;
            return;
        end
    end
end
