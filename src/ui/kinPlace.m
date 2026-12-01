function kinPlace(app)
% KINPLACE  Dat bang DONG HOC va nut DONG HOC theo pixel, tinh tu kich thuoc that cua khung 3D.
%   Goi khi khung 3D doi kich thuoc (SizeChangedFcn) va khi an / hien Teach Pendant.
    if ~isfield(app.UI, 'pKin') || ~isvalid(app.UI.pKin), return; end
    pp = getpixelposition(app.UI.p3D);
    W = pp(3); H = pp(4);
    if app.S.pendantVisible
        wK = 0.50 * W;
    else
        wK = min(0.34 * W, 560);
    end
    set(app.UI.pKin, 'Units', 'pixels', 'Position', [8, 0.10 * H, wK, 0.86 * H]);
    wB = min(0.117 * W, 120);
    set(app.UI.btnKin, 'Units', 'pixels', 'Position', [W - wB - 10, 0.928 * H, wB, 0.045 * H]);
    if app.S.kinPanelVisible
        drawnow;
        kinLayout(app);
    end
end
