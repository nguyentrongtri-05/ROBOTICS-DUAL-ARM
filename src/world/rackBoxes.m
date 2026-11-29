function B = rackBoxes(app)
    % Vat can dong: ngan keo May PT va khay (than, tay cam, ong mau trong o) khi khay khong bi hut.
    % B: mang struct (name, mn, mx, allow); allow = do ep cho phep (m).
    g = rackGeom();
    dx = g.drawerTravel * app.S.an.pos;
    B = struct('name', {}, 'mn', {}, 'mx', {}, 'allow', {});
    B(end+1) = mkB('Ngan keo May PT', [0.708 + dx, 0.050, -0.057], [0.878 + dx, 0.180, -0.047], 0);
    B(end+1) = mkB('Ngan keo May PT', [0.700 + dx, 0.045, -0.057], [0.708 + dx, 0.185, -0.013], 0);
    if rackHeldBy(app) > 0 || strcmp(app.S.rack.state, 'inside'), return; end
    T = app.S.rack.T;
    h = g.size / 2;
    [mn, mx] = localBox(T, [-h(1), -h(2), 0], [h(1), h(2), g.size(3)]);
    B(end+1) = mkB('Khay mau', mn, mx, 0);
    [mn, mx] = localBox(T, g.handleMin, g.handleMax);
    B(end+1) = mkB('Tay cam khay', mn, mx, 0.004);   % dau hut cao su ep nhe len tay cam
    for k = find(app.S.rackSlots)
        p = rackSlotLocal(k);
        [mn, mx] = localBox(T, [p(1:2) - 0.012, p(3) - 0.021], [p(1:2) + 0.012, p(3) + 0.021]);
        B(end+1) = mkB(sprintf('Mau trong o khay %d', k), mn, mx, 0); %#ok<AGROW>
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
