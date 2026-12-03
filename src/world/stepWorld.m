function moved = stepWorld(app, dt)
    % 1 bang tai chung (OT#3, doc +Y tai x = S.convX) chay voi van toc S.convSpeed (m/s) trong dt (s).
    % Hai tram gap doi dien: tram 1 (y = S.stop1Y, R1) co chan bat len theo OT#4; tram 2 (y = S.stop2Y,
    % cuoi bang tai, R2). Chan tram 1 ha xuong thi phoi chay qua toi tram 2 -> robot nao ranh thi lay.
    % Cong quet ma vach o y = S.scanY (truoc tram 1). Nhieu phoi xep hang cach nhau toi thieu S.convGap;
    % mau robot vua hut ma con thap trong lan bang tai van chan hang phia sau.
    % OT#5 giu ON: bo cap phoi tu dong cap 1 phoi moi S.prod.feedPeriod (s) toi khi du lo S.prod.lotSize.
    moved = false;
    if app.S.eStop, return; end
    moved = stepAnalyzer(app, dt);
    if app.S.out(5) && app.S.lotFed < app.S.prod.lotSize
        app.S.feedT = app.S.feedT + dt;
        if app.S.feedT >= app.S.prod.feedPeriod && spawnSample(app, true)
            app.S.feedT = 0;
            moved = true;
        end
    end
    if isempty(app.S.smp) || ~app.S.out(3), return; end
    idx = find(strcmp({app.S.smp.state}, 'conv'));
    if isempty(idx), return; end
    ys = arrayfun(@(k) app.S.smp(k).pos(2), idx);
    [~, ord] = sort(ys, 'descend');     % phoi dau hang (gan cuoi bang tai) truoc
    lim = app.S.stop2Y;
    hb = heldInLane(app);
    for k = idx(ord)
        y0 = app.S.smp(k).pos(2);
        if app.S.out(4) && y0 <= app.S.stop1Y + 0.0005
            % chan tram 1 dang bat len. Dung sai 0.5 mm nhu cam bien IN#1: phoi xep hang sau mau dang
            % hut (vi tri tinh tu FK) co the lech ~1e-8 m qua tram -> truoc day chan khong giu, phoi troi di
            lim = min(lim, app.S.stop1Y);
        end
        lim = min([lim, hb(hb >= y0) - app.S.convGap]);
        y1 = max(min(y0 + app.S.convSpeed * dt, lim), y0);
        if y1 > y0
            app.S.smp(k).pos(2) = y1;
            moved = true;
            if y0 < app.S.scanY && y1 >= app.S.scanY
                scanSample(app, k);          % mau di qua cong quet ma vach
            end
        end
        lim = y1 - app.S.convGap;
    end
end

function c = heldInLane(app)
    % Toa do Y cua cac mau dang duoc hut ma day mau con thap hon dinh nap cua mau tren bang tai
    % (z tam < 0.07 m) va nam trong lan bang tai.
    c = zeros(1, 0);
    for k = find(ismember({app.S.smp.state}, {'r1_grip', 'r2_grip'}))
        rIdx = app.S.smp(k).state(2) - '0';
        [~, T] = fkR(app, rIdx, app.S.qDeg(rIdx, :));
        p = heldCenter(app, T, k);
        if p(3) < 0.07 && abs(p(1) - app.S.convX) < 0.03
            c(end+1) = p(2); %#ok<AGROW>
        end
    end
end
