function v = getInput(app, n)
% GETINPUT  Trang thai IN#n nhin tu tu dang chay (S.curCab).
%   IN#10/11 = OT#9/10 cua tu kia (day lien dong), co the FORCE rieng (S.inForceX).
%   IN#8 / IN#9 moi tu co rieng (dau vao May PT / tram gap cua tu do); IN#7, IN#12 chung.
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
        case 1, v = sampleAtY(app, app.S.stop1Y);   % phoi dung o tram 1 (R1)
        case 2, v = app.S.out(1) && (sampleHeldBy(app, 1) > 0 || rackHeldBy(app, 1) > 0);
        case 3, v = app.S.out(2) && (sampleHeldBy(app, 2) > 0 || rackHeldBy(app, 2) > 0);
        case 4, v = fillEmpty(app, 1);              % khay rong nam tai tram xep 1
        case 5, v = sampleAtY(app, app.S.stop2Y);   % phoi toi tram 2 (cuoi bang tai, R2)
        case 6, v = fillEmpty(app, 2);              % khay rong nam tai tram xep 2
        case 7, v = app.S.doorClosed;
        case 8, v = exchangeReady(app, app.S.curCab);   % dau vao May PT cua tu san sang doi khay
        case 9, v = scanAtStop(app, app.S.curCab);   % quet ma: mau o tram gap cua tu doc OK
        case 12, v = app.S.lotFed >= app.S.prod.lotSize && ~any(strcmp({app.S.smp.state}, 'conv'));   % het lo
        otherwise, v = false;
    end
end

function v = scanAtStop(app, cab)
    % Co mau o tram gap cua tu (TU 1: tram 1 / IN#1, TU 2: tram 2 / IN#5): ket qua quet cua chinh mau do.
    % Tram trong: ket qua lan quet gan nhat.
    stop = app.S.stop1Y;
    if cab == 2, stop = app.S.stop2Y; end
    for k = find(strcmp({app.S.smp.state}, 'conv'))
        if abs(app.S.smp(k).pos(2) - stop) < 0.0005
            v = app.S.smp(k).scanned && app.S.smp(k).good;
            return;
        end
    end
    v = app.S.scan.done && app.S.scan.ok;
end

function v = fillEmpty(app, side)
    k = rackAt(app, rackStation('fill', side));
    v = k > 0 && ~any(app.S.racks(k).slots);
end

function v = exchangeReady(app, side)
    % San sang doi khay: may san sang, ngan keo dau vao <side> dang mo va trong, cua ra co khay rong
    an = app.S.an(side);
    kOut = rackAt(app, rackStation('out', side));
    v = app.S.analyzerReady && strcmp(an.state, 'open') && an.pos == 0 && ...
        rackAt(app, rackStation('drawer', side)) == 0 && kOut > 0 && ~any(app.S.racks(kOut).slots);
end

function v = sampleAtY(app, y)
    v = false;
    for k = find(strcmp({app.S.smp.state}, 'conv'))
        if abs(app.S.smp(k).pos(2) - y) < 0.0005
            v = true;
            return;
        end
    end
end
