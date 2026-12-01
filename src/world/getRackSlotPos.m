function pSlot = getRackSlotPos(slotIdx, where)
    % Tam o khay slotIdx trong he world khi khay nam tai tram 'fill' (khay A) / 'station' (khay B, mac dinh).
    % Z = 0.022 (tam mau tren bang tai, giu nhu cu de so sanh).
    if nargin < 2, where = 'station'; end
    T = rackPoseAt(where, 0);
    p = T * [rackSlotLocal(slotIdx), 1]';
    pSlot = [p(1:2)', 0.022];
end
