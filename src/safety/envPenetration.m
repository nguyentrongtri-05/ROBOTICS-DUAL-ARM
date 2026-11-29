function [pen, name, box] = envPenetration(app, C, R)
    % Do ngam sau lon nhat (m) cua cac khoi cau vao vat can. pen <= 0: khong cham.
    pen = -inf;
    name = '';
    box = [];
    obs = app.S.obstacles;
    for k = 1:numel(obs)
        p = max(R - distPtsToBox(C, obs(k).mn, obs(k).mx));
        if p > pen
            pen = p;
            name = obs(k).name;
            box = [obs(k).mn; obs(k).mx];
        end
    end
    % Vat can dong: khay (di chuyen duoc), tay cam, ong mau trong khay, ngan keo May PT
    B = rackBoxes(app);
    for k = 1:numel(B)
        p = max(R - distPtsToBox(C, B(k).mn, B(k).mx)) - B(k).allow;
        if p > pen
            pen = p;
            name = B(k).name;
            box = [B(k).mn; B(k).mx];
        end
    end
    [mnS, mxS] = sampleBox(app);
    for k = 1:size(mnS, 1)
        % Dau hut cao su cho phep ep nhe 4 mm len nap mau
        p = max(R - distPtsToBox(C, mnS(k, :), mxS(k, :))) - 0.004;
        if p > pen
            pen = p;
            name = 'Phoi mau';
            box = [mnS(k, :); mxS(k, :)];
        end
    end
end

function d = distPtsToBox(C, mn, mx)
    dx = max(max(mn(1) - C(:, 1), C(:, 1) - mx(1)), 0);
    dy = max(max(mn(2) - C(:, 2), C(:, 2) - mx(2)), 0);
    dz = max(max(mn(3) - C(:, 3), C(:, 3) - mx(3)), 0);
    d = sqrt(dx.^2 + dy.^2 + dz.^2);
end
