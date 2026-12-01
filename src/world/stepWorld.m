function moved = stepWorld(app, dt)
    % Hai lan song song: Bang tai 1 (OT#3, doc +Y, toi R1) va Bang tai 2 (OT#4, doc +X, toi R2)
    % chay voi van toc S.conv1Speed / S.conv2Speed (m/s) trong khoang thoi gian dt (s).
    % Moi bang tai co cong quet ma vach rieng (BT1: y = S.scanY, BT2: x = S.scanX).
    % Nhieu phoi tren cung bang tai xep hang, cach nhau toi thieu S.convGap. Mau robot vua hut
    % nhung con thap trong lan bang tai van chan hang phia sau (khong cho chay vao duoi dau hut).
    moved = false;
    if app.S.eStop, return; end
    moved = stepAnalyzer(app, dt);
    if isempty(app.S.smp), return; end
    st = {app.S.smp.state};
    if app.S.out(3)
        idx = find(strcmp(st, 'conv1'));
        if ~isempty(idx)
            ys = arrayfun(@(k) app.S.smp(k).pos(2), idx);
            [~, ord] = sort(ys, 'descend');     % phoi dau hang (gan cam bien) truoc
            lim = app.S.conv1StopY;
            hb = heldInLane(app, 2, 1, 0.22);
            for k = idx(ord)
                y0 = app.S.smp(k).pos(2);
                lim = min([lim, hb(hb >= y0) - app.S.convGap]);
                y1 = max(min(y0 + app.S.conv1Speed * dt, lim), y0);
                if y1 > y0
                    app.S.smp(k).pos(2) = y1;
                    moved = true;
                    if y0 < app.S.scanY && y1 >= app.S.scanY
                        scanSample(app, k, 1);    % mau di qua cong quet ma vach BT1
                    end
                end
                lim = y1 - app.S.convGap;
            end
        end
    end
    if app.S.out(4)
        idx = find(strcmp(st, 'conv2'));
        if ~isempty(idx)
            xs = arrayfun(@(k) app.S.smp(k).pos(1), idx);
            [~, ord] = sort(xs, 'descend');
            lim = app.S.conv2StopX;
            hb = heldInLane(app, 1, 2, 0.26);
            for k = idx(ord)
                x0 = app.S.smp(k).pos(1);
                lim = min([lim, hb(hb >= x0) - app.S.convGap]);
                x1 = max(min(x0 + app.S.conv2Speed * dt, lim), x0);
                if x1 > x0
                    app.S.smp(k).pos(1) = x1;
                    moved = true;
                    if x0 < app.S.scanX && x1 >= app.S.scanX
                        scanSample(app, k, 2);    % mau di qua cong quet ma vach BT2
                    end
                end
                lim = x1 - app.S.convGap;
            end
        end
    end
end

function c = heldInLane(app, moveAx, laneAx, laneVal)
    % Toa do (theo chieu chay bang tai) cua cac mau dang duoc hut ma day mau con thap hon
    % dinh nap cua mau tren bang tai (z tam < 0.07 m) va nam trong lan bang tai.
    c = zeros(1, 0);
    for k = find(ismember({app.S.smp.state}, {'r1_grip', 'r2_grip'}))
        rIdx = app.S.smp(k).state(2) - '0';
        [~, T] = fkR(app, rIdx, app.S.qDeg(rIdx, :));
        p = heldCenter(app, T, k);
        if p(3) < 0.07 && abs(p(laneAx) - laneVal) < 0.03
            c(end+1) = p(moveAx); %#ok<AGROW>
        end
    end
end
