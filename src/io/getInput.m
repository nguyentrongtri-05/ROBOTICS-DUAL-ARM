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
        case 2, v = app.S.out(1) && (sampleHeldBy(app, 1) > 0 || rackHeldBy(app, 1) > 0);
        case 3, v = app.S.out(2) && (sampleHeldBy(app, 2) > 0 || rackHeldBy(app, 2) > 0);
        case 4, v = rackEmptyAt(app, 'fill');      % co khay rong nam tai tram nap
        case 5, v = anyAt(app, 'conv2', 1, app.S.conv2StopX);   % phoi toi cuoi BT2
        case 6, v = rackEmptyAt(app, 'station');   % co khay rong nam tai tram B
        case 7, v = app.S.doorClosed;
        case 8, v = app.S.analyzerReady && strcmp(app.S.an.state, 'open');   % san sang & ngan keo dang mo
        case 9, v = scanAtStop(app, app.S.curCab);   % quet ma: mau o chan cuoi bang tai cua tu doc OK
        otherwise, v = false;
    end
end

function v = scanAtStop(app, lane)
    % Co mau o chan cuoi bang tai cua lan (TU 1: BT1 / IN#1, TU 2: BT2 / IN#5): ket qua quet cua chinh
    % mau do (bang tai co the xep hang nhieu mau). Chan cuoi trong: ket qua lan quet gan nhat cua lan.
    if lane == 2
        st = 'conv2'; ax = 1; stop = app.S.conv2StopX;
    else
        st = 'conv1'; ax = 2; stop = app.S.conv1StopY;
    end
    for k = find(strcmp({app.S.smp.state}, st))
        if abs(app.S.smp(k).pos(ax) - stop) < 0.0005
            v = app.S.smp(k).scanned && app.S.smp(k).good;
            return;
        end
    end
    v = app.S.scan(lane).done && app.S.scan(lane).ok;
end

function v = rackEmptyAt(app, where)
    k = find(strcmp({app.S.racks.state}, where), 1);
    v = ~isempty(k) && ~any(app.S.racks(k).slots);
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
