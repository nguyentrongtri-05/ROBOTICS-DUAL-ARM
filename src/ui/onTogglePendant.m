function onTogglePendant(app, ~, ~, showIt)
% ONTOGGLEPENDANT  An/hien bang Teach Pendant de phong to khung 3D.
%   onTogglePendant(app)            dao trang thai (nut AN/HIEN PENDANT, phim F2)
%   onTogglePendant(app,[],[],tf)   tf = true (hien) / false (an)
    if nargin < 4 || isempty(showIt)
        showIt = ~app.S.pendantVisible;
    end
    showIt = logical(showIt);
    if showIt == app.S.pendantVisible
        return;
    end
    ax = app.ax;
    % Ty le zoom hien tai cua nguoi dung so voi zoom tu dong (giu nguyen sau khi doi khung)
    r = tand(ax.CameraViewAngle / 2) / tand(autoViewAngle(ax) / 2);

    app.S.pendantVisible = showIt;
    applyPendantLayout(app);
    % Ep MATLAB tinh lai khung ve 3D sau khi doi kich thuoc panel
    % (neu khong, canh 3D van ve theo kich thuoc cu va bi lech trai)
    drawnow;
    p = ax.Position;
    ax.Position = p + [0 0 1e-3 0];
    drawnow;
    ax.Position = p;

    if showIt
        r = r * app.S.pendantHiddenZoom;
        logEvent(app, 'Hien Teach Pendant');
    else
        r = r / app.S.pendantHiddenZoom;
        logEvent(app, 'An Teach Pendant - khung 3D toan man hinh (F2 de hien lai)');
    end
    ax.CameraViewAngle = 2 * atand(tand(autoViewAngle(ax) / 2) * r);
end

function a = autoViewAngle(ax)
% Goc nhin tu dong (vua khit hop do thi) voi kich thuoc truc hien tai.
    ax.CameraViewAngleMode = 'auto';
    a = ax.CameraViewAngle;
end
