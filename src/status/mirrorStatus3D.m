function mirrorStatus3D(app)
% MIRRORSTATUS3D  Sao chep dong trang thai LCD sang dong thu nho tren khung 3D
%   (dung khi Teach Pendant bi an).
    if ~isfield(app.UI, 'lblStatus3D') || ~isgraphics(app.UI.lblStatus3D), return; end
    src = app.UI.lblStatus;
    set(app.UI.lblStatus3D, 'String', src.String, ...
        'ForegroundColor', src.ForegroundColor, 'BackgroundColor', src.BackgroundColor);
end
