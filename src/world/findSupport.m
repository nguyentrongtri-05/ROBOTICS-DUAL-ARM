function [surf, kind, tgt, slot] = findSupport(app, xy)
    slot = 0;
    tgt = [];
    atStation = strcmp(app.S.rack.state, 'station');   % o khay chi dung duoc khi khay nam tai tram
    for k = 1:6 * atStation
        ps = getRackSlotPos(k);
        d = norm(xy - ps(1:2));
        if d <= 0.006 && ~app.S.rackSlots(k)
            surf = -0.016; kind = 'rack'; tgt = ps(1:2); slot = k;
            return;
        elseif d <= 0.020 && app.S.rackSlots(k)
            surf = 0.026; kind = 'rackbusy'; tgt = ps(1:2); slot = k;
            return;
        end
    end
    if atStation && xy(1) >= 0.70 && xy(1) <= 0.86 && xy(2) >= -0.08 && xy(2) <= 0.04
        dd = arrayfun(@(k) norm(xy - getRackSlotPos(k) * [1 0; 0 1; 0 0]), 1:6);
        [~, slot] = min(dd);
        ps = getRackSlotPos(slot);
        surf = -0.0245; kind = 'racktop'; tgt = ps(1:2);
        return;
    end
    if abs(xy(1) - 0.56) <= 0.040 && abs(xy(2) - 0.42) <= 0.030
        surf = -0.053; kind = 'bin'; tgt = [0.56, 0.42];   % thung loai mau
        return;
    end
    rc = [0.22, 0.26];
    if norm(xy - rc) <= 0.085
        a = deg2rad(app.S.rotaryAngleDeg);
        surf = 0.003; kind = 'rotary';
        tgt = rc + ([cos(a), -sin(a); sin(a), cos(a)] * [0; -0.07])';
        return;
    end
    if xy(1) >= 0.34 && xy(1) <= 0.94 && abs(xy(2) - 0.26) <= 0.055
        surf = 0.003; kind = 'conv2'; tgt = [xy(1), 0.26];
        return;
    end
    if abs(xy(1) - 0.22) <= 0.055 && xy(2) >= -0.42 && xy(2) <= 0.14
        surf = 0.003; kind = 'conv1'; tgt = [0.22, xy(2)];
        return;
    end
    surf = -0.057; kind = 'free';
end
