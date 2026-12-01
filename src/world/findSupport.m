function [surf, kind, tgt, slot, ri] = findSupport(app, xy)
    % Mat do ben duoi diem xy khi tha mau: o khay (khay A tai tram nap / khay B tai tram B),
    % mat khay, thung loai, Bang tai 1 / 2 hoac mat ban. ri = chi so khay (0 neu khong phai khay).
    slot = 0;
    ri = 0;
    tgt = [];
    g = rackGeom();
    for r = 1:numel(app.S.racks)
        rk = app.S.racks(r);
        if ~any(strcmp(rk.state, {'fill', 'station'})), continue; end   % o khay chi dung duoc khi khay nam tai tram
        for k = 1:6
            p = rk.T * [rackSlotLocal(k), 1]';
            ps = p(1:2)';
            d = norm(xy - ps);
            if d <= 0.006 && ~rk.slots(k)
                surf = -0.016; kind = 'rack'; tgt = ps; slot = k; ri = r;
                return;
            elseif d <= 0.020 && rk.slots(k)
                surf = 0.026; kind = 'rackbusy'; tgt = ps; slot = k; ri = r;
                return;
            end
        end
        c = rk.T(1:2, 4)';
        if all(abs(xy - c) <= g.size(1:2) / 2)
            dd = zeros(1, 6);
            for k = 1:6
                p = rk.T * [rackSlotLocal(k), 1]';
                dd(k) = norm(xy - p(1:2)');
            end
            [~, slot] = min(dd);
            p = rk.T * [rackSlotLocal(slot), 1]';
            surf = -0.0245; kind = 'racktop'; tgt = p(1:2)'; ri = r;
            return;
        end
    end
    b = binGeom();
    for k = 1:size(b.xy, 1)
        if all(abs(xy - b.xy(k, :)) <= b.size(1:2) / 2 - [0.010 0.010])
            surf = b.floorZ; kind = 'bin'; tgt = b.xy(k, :);   % thung loai mau
            return;
        end
    end
    if xy(1) >= 0.34 && xy(1) <= 0.94 && abs(xy(2) - 0.26) <= 0.055
        surf = 0.003; kind = 'conv2'; tgt = [xy(1), 0.26];
        return;
    end
    if abs(xy(1) - 0.22) <= 0.055 && xy(2) >= -0.30 && xy(2) <= -0.065
        surf = 0.003; kind = 'conv1'; tgt = [0.22, xy(2)];
        return;
    end
    surf = -0.057; kind = 'free';
end
