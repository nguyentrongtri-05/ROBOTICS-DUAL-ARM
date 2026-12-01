function onKeyPress(app, ~, evt)
    key = lower(evt.Key);
    if strcmp(key, 'escape')
        onHold(app, [], []);
        return;
    end
    if strcmp(key, 'f2')
        onTogglePendant(app, [], []);
        return;
    end
    if strcmp(key, 'f3')
        onToggleKinPanel(app, [], []);
        return;
    end
    if ~app.S.keyJog, return; end
    obj = app.fig.CurrentObject;
    if ~isempty(obj) && isprop(obj, 'Style') && strcmp(obj.Style, 'edit')
        return;
    end
    key = strrep(key, 'numpad', '');
    plusKeys  = {'1', '2', '3', '4', '5', '6'};
    minusKeys = {'q', 'w', 'e', 'r', 't', 'y'};
    k = find(strcmp(plusKeys, key), 1);
    if ~isempty(k), onCartesianJog(app, k, +1); return; end
    k = find(strcmp(minusKeys, key), 1);
    if ~isempty(k), onCartesianJog(app, k, -1); return; end
    if strcmp(key, '7')
        onSetRotary(app, app.S.rotaryAngleDeg + 2);
    elseif strcmp(key, 'u')
        onSetRotary(app, app.S.rotaryAngleDeg - 2);
    end
end
