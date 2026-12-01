function ri = rackHeldBy(app, rIdx)
    % Chi so khay (1 = A, 2 = B) dang duoc robot rIdx hut; 0 = khong hut khay nao.
    % rackHeldBy(app) (khong co rIdx): khay bat ky dang bi robot nao hut.
    ri = 0;
    for k = 1:numel(app.S.racks)
        st = app.S.racks(k).state;
        if nargin < 2
            if any(strcmp(st, {'r1_grip', 'r2_grip'})), ri = k; return; end
        elseif strcmp(st, sprintf('r%d_grip', rIdx))
            ri = k; return;
        end
    end
end
