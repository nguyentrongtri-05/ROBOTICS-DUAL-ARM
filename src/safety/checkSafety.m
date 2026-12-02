function [ok, why] = checkSafety(app, rIdx, qDeg)
    ok = true;
    why = '';
    other = 3 - rIdx;
    [Cn, Rn] = robotSpheres(app, rIdx, qDeg);
    haveCur = false;
    if app.S.collEnable
        [Co, Ro] = robotSpheres(app, other, app.S.qDeg(other, :));
        gapN = minGap(Cn, Rn, Co, Ro);
        if gapN < app.S.collClear
            [Cc, Rc] = robotSpheres(app, rIdx, app.S.qDeg(rIdx, :));
            haveCur = true;
            if gapN <= minGap(Cc, Rc, Co, Ro) + 1e-9
                ok = false;
                why = sprintf('Nguy co VA CHAM R1-R2 (khe ho %.0f mm)', gapN * 1000);
                noteBlocked(app, []);
                return;
            end
        end
    end
    if app.S.envCollEnable
        [pen, name, bx] = envPenetration(app, Cn, Rn);
        if pen > app.S.envTol
            if ~haveCur
                [Cc, Rc] = robotSpheres(app, rIdx, app.S.qDeg(rIdx, :));
            end
            penC = envPenetration(app, Cc, Rc);
            if pen > penC + 1e-6
                ok = false;
                why = sprintf('VA CHAM MOI TRUONG: R%d cham "%s" (ngam %.1f mm)', rIdx, name, pen * 1000);
                noteBlocked(app, bx);
                return;
            end
        end
    end
    if app.S.zoneEnable
        [~, Tn] = fkR(app, rIdx, qDeg);
        [~, Tc] = fkR(app, rIdx, app.S.qDeg(rIdx, :));
        [~, To] = fkR(app, other, app.S.qDeg(other, :));
        if inZone(app, Tn(1:3, 4)) && ~inZone(app, Tc(1:3, 4)) && inZone(app, To(1:3, 4))
            ok = false;
            why = sprintf('VUNG GIAO THOA giua 2 tram gap dang bi R%d chiem', other);
            noteBlocked(app, []);
            return;
        end
    end
    if app.S.hitVisible
        hideHitBox(app);
    end
end

function in = inZone(app, p)
    in = all(abs(p(:)' - app.S.zoneCenter) <= app.S.zoneSize / 2);
end

function g = minGap(Ca, Ra, Cb, Rb)
    D = sqrt(sum((permute(Ca, [1 3 2]) - permute(Cb, [3 1 2])).^2, 3)) - (Ra + Rb');
    g = min(D(:));
end

function noteBlocked(app, bx)
    if app.S.lab.id > 0
        app.S.lab.blocked = app.S.lab.blocked + 1;
    end
    if ~isempty(bx)
        showHitBox(app, bx);
    end
end
