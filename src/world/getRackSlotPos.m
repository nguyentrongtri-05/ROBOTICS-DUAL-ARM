function pSlot = getRackSlotPos(slotIdx)
    idx = max(1, min(slotIdx, 6));
    row = floor((idx-1)/3);
    col = mod(idx-1, 3);
    pSlot = [0.735 + col * 0.045, -0.045 + row * 0.050, 0.022];
end
