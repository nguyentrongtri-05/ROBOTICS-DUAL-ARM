function [outV, inV, inF] = ioViewVals(app)
% IOVIEWVALS  Trang thai OT#1..10 / IN#1..12 nhin tu tu dang hien tren pendant (S.viewCab),
%   va co FORCE cua tung dau vao (inF). Dung cho hien thi.
    c = app.S.curCab;
    app.S.curCab = app.S.viewCab;
    outV = false(1, 10);
    inV = false(1, 12);
    for n = 1:10, outV(n) = getOutput(app, n); end
    for n = 1:12, inV(n) = getInput(app, n); end
    app.S.curCab = c;
    inF = ~isnan(app.S.inForce);
    inF(10:11) = ~isnan(app.S.inForceX(app.S.viewCab, :));
end
