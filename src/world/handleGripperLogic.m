function handleGripperLogic(app, rIdx)
    [~, T_tcp] = fkR(app, rIdx, app.S.qDeg(rIdx, :));
    heldBy = 0;
    if strcmp(app.S.sampleState, 'r1_grip'), heldBy = 1; end
    if strcmp(app.S.sampleState, 'r2_grip'), heldBy = 2; end
    rackMine = rackHeldBy(app) == rIdx;
    if app.S.out(rIdx)
        if heldBy == rIdx || rackMine, return; end      % dang hut san
        if tryPickRack(app, rIdx, T_tcp), return; end   % dau hut o tay cam khay
        if heldBy == 0
            tryPickSample(app, rIdx, T_tcp);
        end
    elseif rackMine
        placeRack(app, rIdx, T_tcp);
    elseif heldBy == rIdx
        placeSample(app, rIdx, T_tcp);
    else
        showStatus(app, sprintf('[DOUT OT#(%d) OFF] R%d tat van hut.', rIdx, rIdx), 'ok');
    end
end
