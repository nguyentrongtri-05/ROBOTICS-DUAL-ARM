function f = makeArc3(pA, pB, pC)
    % Cung tron di qua 3 diem A -> B -> C (MOVC). Tra ve [] neu 3 diem thang hang.
    f = [];
    a = pA(:); b = pB(:); c = pC(:);
    ab = b - a;
    ac = c - a;
    n = cross(ab, ac);
    if norm(n) < 1e-9
        return;
    end
    center = a + (cross(n, ab) * dot(ac, ac) + cross(ac, n) * dot(ab, ab)) / (2 * dot(n, n));
    r = norm(a - center);
    e1 = (a - center) / r;
    e2 = cross(n / norm(n), e1);
    angC = atan2(dot(c - center, e2), dot(c - center, e1));
    if angC <= 0
        angC = angC + 2*pi;
    end
    f = @(u) center + r * (cos(u * angC) * e1 + sin(u * angC) * e2);
end
