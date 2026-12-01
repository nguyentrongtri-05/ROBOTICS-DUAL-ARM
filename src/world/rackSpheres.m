function [C, R] = rackSpheres(app, T, ri)
    % Khoi cau xap xi khay ri dang bi hut (lui 4 mm so voi mat day) + ong mau trong khay
    [gx, gy] = ndgrid([-0.06 -0.02 0.02 0.06], [-0.04 0 0.04]);
    P = [gx(:), gy(:), 0.024 * ones(numel(gx), 1)];
    for k = find(app.S.racks(ri).slots)
        P = [P; rackSlotLocal(k)]; %#ok<AGROW>
    end
    W = T * [P'; ones(1, size(P, 1))];
    C = W(1:3, :)';
    R = 0.020 * ones(size(C, 1), 1);
end
