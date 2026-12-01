function handleGripperLogic(app, rIdx)
    [~, T_tcp] = fkR(app, rIdx, app.S.qDeg(rIdx, :));
    kHeld = sampleHeldBy(app, rIdx);
    rackMine = rackHeldBy(app, rIdx) > 0;
    if app.S.out(rIdx)
        if kHeld > 0 || rackMine, return; end           % dang hut san
        if tryPickRack(app, rIdx, T_tcp), return; end   % dau hut o tay cam khay
        tryPickSample(app, rIdx, T_tcp);
    elseif rackMine
        placeRack(app, rIdx, T_tcp);
    elseif kHeld > 0
        placeSample(app, rIdx, T_tcp, kHeld);
    else
        showStatus(app, sprintf('[DOUT OT#(%d) OFF] R%d tat van hut.', rIdx, rIdx), 'ok');
    end
end
