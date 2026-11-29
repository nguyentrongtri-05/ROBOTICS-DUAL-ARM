function tryPickSample(app, rIdx, T_tcp)
    if ~any(strcmp(app.S.sampleState, {'conv1', 'conv2', 'rotary', 'free'}))
        showStatus(app, sprintf('[DOUT OT#(%d) ON] R%d bat hut - khong co mau de hut.', rIdx, rIdx), 'ok');
        return;
    end
    pTcp = T_tcp(1:3, 4)';
    zT = T_tcp(1:3, 3)';
    c = app.S.samplePos;
    capTop = c(3) + 0.028;
    dxy = norm(pTcp(1:2) - c(1:2));
    dz = pTcp(3) - capTop;
    tilt = acosd(max(min(-zT(3), 1), -1));
    if dxy <= 0.006 && dz >= -0.004 && dz <= 0.005 && tilt <= 15
        app.S.sampleState = sprintf('r%d_grip', rIdx);
        off = inv_tform(T_tcp) * [c(:); 1];
        app.S.gripOffset = off(1:3)';
        showStatus(app, sprintf('[HUT OK] R%d hut mau: lech XY %.1f mm, Z %+.1f mm, nghieng %.1f deg.', ...
            rIdx, dxy * 1000, dz * 1000, tilt), 'ok');
    else
        showStatus(app, sprintf('[HUT TRUOT] R%d: lech XY %.1f mm (<=6), Z %+.1f mm (-4..+5), nghieng %.0f deg -> khong hut duoc!', ...
            rIdx, dxy * 1000, dz * 1000, tilt), 'warn');
    end
end
