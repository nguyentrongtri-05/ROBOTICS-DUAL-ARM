function restoreLabLot(app)
% RESTORELABLOT  Tra lai co lo san xuat da luu khi bat dau Bai 3 (Bai 3 dung lo ngan S.lab3Lot).
    if ~isempty(app.S.lab.prevLot)
        app.S.prod.lotSize = app.S.lab.prevLot;
        app.S.lab.prevLot = [];
    end
end
