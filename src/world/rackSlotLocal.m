function p = rackSlotLocal(slotIdx)
    % Tam ong mau o thu slotIdx trong he toa do khay
    g = rackGeom();
    ps = getRackSlotPos(slotIdx);
    p = [ps(1:2) - g.stationXY, g.slotZ];
end
