function rotateTableTo(app, newAng)
    oldAng = app.S.rotaryAngleDeg;
    app.S.rotaryAngleDeg = newAng;
    pCenter = [0.22, 0.26];
    dAng = deg2rad(newAng - oldAng);
    R2d = [cos(dAng), -sin(dAng); sin(dAng), cos(dAng)];
    for k = find(strcmp({app.S.smp.state}, 'rotary'))
        relVec = app.S.smp(k).pos(1:2) - pCenter;
        app.S.smp(k).pos(1:2) = pCenter + (R2d * relVec')';
    end
end
