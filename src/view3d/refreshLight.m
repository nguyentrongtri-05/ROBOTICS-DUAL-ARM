function refreshLight(app)
    try
        if isfield(app.G, 'hLight') && isvalid(app.G.hLight)
            camlight(app.G.hLight, 'headlight');
        end
        updateEnvCulling(app.ax, app.G);
    catch
    end
end
