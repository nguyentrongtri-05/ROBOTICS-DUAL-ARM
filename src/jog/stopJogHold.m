function stopJogHold(app)
% STOPJOGHOLD  Nha nut jog (onMouseUp) / HOLD: dung jog lien tuc, tra mau nut.
    h = app.S.jogHold;
    if isempty(h), return; end
    app.S.jogHold = [];
    if isgraphics(h.src)
        set(h.src, 'BackgroundColor', h.bg);
    end
end
