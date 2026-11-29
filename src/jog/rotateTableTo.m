function rotateTableTo(app, newAng)
    oldAng = app.S.rotaryAngleDeg;
    app.S.rotaryAngleDeg = newAng;
    if strcmp(app.S.sampleState, 'rotary')
        pCenter = [0.22, 0.26];
        relVec = app.S.samplePos(1:2) - pCenter;
        dAng = deg2rad(newAng - oldAng);
        R2d = [cos(dAng), -sin(dAng); sin(dAng), cos(dAng)];
        app.S.samplePos(1:2) = pCenter + (R2d * relVec')';
    end
end
