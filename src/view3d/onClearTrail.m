function onClearTrail(app, ~, ~)
    app.S.trail = {zeros(0, 3), zeros(0, 3)};
    set(app.G.hTrailR1, 'XData', nan, 'YData', nan, 'ZData', nan);
    set(app.G.hTrailR2, 'XData', nan, 'YData', nan, 'ZData', nan);
    showStatus(app, '[TRAIL] Da xoa vet quy dao 3D.', 'ok');
end
