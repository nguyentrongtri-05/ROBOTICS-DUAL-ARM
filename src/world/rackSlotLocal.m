function p = rackSlotLocal(slotIdx)
    % Tam ong mau o thu slotIdx (1..6) trong he toa do khay: 3 cot cach 45 mm (X), 2 hang cach 50 mm (Y)
    g = rackGeom();
    idx = max(1, min(slotIdx, 6));
    row = floor((idx - 1) / 3);
    col = mod(idx - 1, 3);
    p = [-0.045 + col * 0.045, -0.025 + row * 0.050, g.slotZ];
end
