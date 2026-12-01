function [C, R] = robotSpheres(app, rIdx, qDeg)
    % Robot duoc xap xi bang chuoi khoi cau doc cac khau (canh tay tren,
    % canh tay duoi, co tay, dau hut) + mau / khay dang duoc hut (neu co).
    [TL, Ttcp] = fkR(app, rIdx, qDeg);
    O2 = TL{3}(1:3, 4);
    O3 = TL{4}(1:3, 4);
    O4 = TL{5}(1:3, 4);
    T0p = TL{7} * [0; 0; -0.040; 1];
    P0 = T0p(1:3);
    zT = Ttcp(1:3, 3);
    [C1, R1] = segSpheres(O2, O3, 0.035);
    [C2, R2] = segSpheres(O3, O4, 0.030);
    [C3, R3] = segSpheres(O4, P0, 0.028);
    sTool = [0.012; 0.025; 0.038];
    C4 = (P0 + zT * sTool')';
    R4 = 0.012 * ones(3, 1);
    C = [C1; C2; C3; C4];
    R = [R1; R2; R3; R4];
    kS = sampleHeldBy(app, rIdx);
    if kS > 0
        C = [C; heldCenter(app, Ttcp, kS)];
        R = [R; 0.018];
    end
    ri = rackHeldBy(app, rIdx);
    if ri > 0
        [Ck, Rk] = rackSpheres(app, Ttcp * app.S.racks(ri).gripT, ri);
        C = [C; Ck];
        R = [R; Rk];
    end
end

function [C, R] = segSpheres(a, b, r)
    L = norm(b - a);
    n = max(2, ceil(L / (0.8 * r)) + 1);
    s = linspace(0, 1, n)';
    C = a(:)' + s .* (b(:)' - a(:)');
    R = r * ones(n, 1);
end
