function applyPendantLayout(app)
% APPLYPENDANTLAYOUT  Sap xep panel 3D / Teach Pendant theo app.S.pendantVisible.
    if isempty(app.fig) || ~isvalid(app.fig), return; end
    if app.S.pendantVisible
        app.UI.pTP.Visible = 'on';
        app.UI.p3D.Position = [0.006 0.012 0.540 0.976];
        app.ax.Position = [0.04 0.085 0.94 0.88];
        app.UI.lblStatus3D.Visible = 'off';
        app.UI.btnPendant.String = 'AN PENDANT >>';
    else
        app.UI.pTP.Visible = 'off';
        app.UI.p3D.Position = [0.006 0.012 0.988 0.976];
        app.ax.Position = [0.03 0.115 0.95 0.850];
        mirrorStatus3D(app);
        app.UI.lblStatus3D.Visible = 'on';
        app.UI.btnPendant.String = '<< HIEN PENDANT';
    end
    % Bang DONG HOC dat theo pixel sau khi khung 3D doi kich thuoc xong
    drawnow;
    kinPlace(app);
end
