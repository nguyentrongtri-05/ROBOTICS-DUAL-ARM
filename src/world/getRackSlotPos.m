function pSlot = getRackSlotPos(slotIdx, stIdx)
    % Tam o khay slotIdx trong he world khi khay nam tai tram stIdx (mac dinh 'F1' = tram xep 1).
    % Z = 0.022 (tam mau tren bang tai, giu nhu cu de so sanh).
    if nargin < 2, stIdx = 'F1'; end
    T = rackPoseAt(stIdx, 0);
    p = T * [rackSlotLocal(slotIdx), 1]';
    pSlot = [p(1:2)', 0.022];
end
