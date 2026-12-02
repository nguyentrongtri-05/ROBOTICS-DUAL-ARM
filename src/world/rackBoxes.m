function B = rackBoxes(app)
    % Vat can dong: 2 ngan keo May PT va 4 khay (than, tay cam, ong mau trong o) khi khay khong bi hut.
    % B: mang struct (name, mn, mx, allow); allow = do ep cho phep (m).
    g = rackGeom();
    B = struct('name', {}, 'mn', {}, 'mx', {}, 'allow', {});
    for i = 1:numel(app.S.an)
        s = g.st(rackStation('drawer', i));
        c = s.xy + [0, g.drawerTravel * app.S.an(i).pos];
        nm = sprintf('Ngan keo dau vao %d May PT', i);
        B(end+1) = mkB(nm, [c - [0.085 0.065], -0.057], [c + [0.085 0.065], -0.047], 0); %#ok<AGROW>
        B(end+1) = mkB(nm, [c(1) - 0.070, c(2) - 0.073, -0.057], [c(1) + 0.070, c(2) - 0.065, -0.013], 0); %#ok<AGROW>
    end
    for r = 1:numel(app.S.racks)
        rk = app.S.racks(r);
        if any(strcmp(rk.state, {'r1_grip', 'r2_grip', 'inside'})), continue; end
        T = rk.T;
        h = g.size / 2;
        [mn, mx] = localBox(T, [-h(1), -h(2), 0], [h(1), h(2), g.size(3)]);
        B(end+1) = mkB(['Khay mau ' rk.name], mn, mx, 0); %#ok<AGROW>
        [mn, mx] = localBox(T, g.handleMin, g.handleMax);
        B(end+1) = mkB(['Tay cam khay ' rk.name], mn, mx, 0.004); %#ok<AGROW>   % dau hut cao su ep nhe len tay cam
        for k = find(rk.slots)
            p = rackSlotLocal(k);
            [mn, mx] = localBox(T, [p(1:2) - 0.012, p(3) - 0.021], [p(1:2) + 0.012, p(3) + 0.021]);
            B(end+1) = mkB(sprintf('Mau trong o %d khay %s', k, rk.name), mn, mx, 0); %#ok<AGROW>
        end
    end
end

function b = mkB(name, mn, mx, allow)
    b = struct('name', name, 'mn', mn, 'mx', mx, 'allow', allow);
end

function [mn, mx] = localBox(T, a, b)
    % AABB the gioi cua hop [a, b] trong he khay T
    [X, Y, Z] = ndgrid([a(1) b(1)], [a(2) b(2)], [a(3) b(3)]);
    P = T * [X(:)'; Y(:)'; Z(:)'; ones(1, 8)];
    mn = min(P(1:3, :), [], 2)';
    mx = max(P(1:3, :), [], 2)';
end
