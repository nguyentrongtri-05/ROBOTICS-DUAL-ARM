function setView3D(app, v)
    view(app.ax, v(1), v(2));
    set(app.ax, 'CameraViewAngleMode', 'auto');
    camzoom(app.ax, 1.3);   % phong to vao o robot (nha xuong rong hon vung lam viec)
    refreshLight(app);
end
