function updateCoordButtons(app)
    modes = {'JOINT', 'WORLD', 'TOOL', 'USER1'};
    for idx = 1:4
        if strcmp(app.S.coordMode, modes{idx})
            app.UI.btnCoord(idx).BackgroundColor = [0.92 0.58 0.12];
            app.UI.btnCoord(idx).ForegroundColor = 'k';
        else
            app.UI.btnCoord(idx).BackgroundColor = [0.26 0.30 0.38];
            app.UI.btnCoord(idx).ForegroundColor = 'w';
        end
    end
end
