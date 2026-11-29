function onToggleKeyJog(app, src, ~)
    app.S.keyJog = logical(src.Value);
    if app.S.keyJog
        showStatus(app, '[KEY JOG] Giu phim 1..6 (+) / Q W E R T Y (-) de jog, 7/U = EXTA, ESC = HOLD.', 'ok');
    else
        showStatus(app, '[KEY JOG] Da tat jog bang ban phim.', 'ok');
    end
end
