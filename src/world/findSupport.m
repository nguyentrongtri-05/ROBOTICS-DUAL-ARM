function [surf, kind, tgt, slot, ri] = findSupport(app, xy)
    % Mat do ben duoi diem xy khi tha mau: o khay (khay nam tai tram xep F1 / F2), mat khay,
    % thung loai, bang tai hoac mat ban. ri = chi so khay (0 neu khong phai khay).
    slot = 0;
    ri = 0;
    tgt = [];
    g = rackGeom();
    for r = 1:numel(app.S.racks)
        rk = app.S.racks(r);
        if ~strcmp(rk.state, 'fill'), continue; end   % o khay chi dung duoc khi khay nam tai tram xep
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
    if abs(xy(1) - app.S.convX) <= 0.055 && xy(2) >= app.S.convY(1) && xy(2) <= app.S.convY(2)
        surf = 0.003; kind = 'conv'; tgt = [app.S.convX, xy(2)];
        return;
    end
    surf = -0.057; kind = 'free';
end
