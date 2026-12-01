function onToggleKinPanel(app, ~, ~, showIt)
% ONTOGGLEKINPANEL  Bat / tat bang DONG HOC (FK / IK / Jacobi / diem ky di) tren khung 3D.
%   onToggleKinPanel(app)            dao trang thai (nut DONG HOC, phim F3)
%   onToggleKinPanel(app,[],[],tf)   tf = true (hien) / false (an)
    if nargin < 4 || isempty(showIt)
        showIt = ~app.S.kinPanelVisible;
    end
    app.S.kinPanelVisible = logical(showIt);
    set(app.UI.pKin, 'Visible', onOff(app.S.kinPanelVisible, 'on', 'off'));
    set(app.UI.btnKin, 'BackgroundColor', onOff(app.S.kinPanelVisible, [0.55 0.42 0.80], [0.36 0.30 0.52]));
    if app.S.kinPanelVisible
        if isempty(app.S.kinIK.ok)
            onKinIK(app, 'tcp');
        end
        drawnow;
        kinLayout(app);
        updateKinPanel(app);
        logEvent(app, 'Mo bang DONG HOC (FK / IK / Jacobi) - F3 de dong');
    end
end
