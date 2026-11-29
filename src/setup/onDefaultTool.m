function onDefaultTool(app, ~, ~)
    def = [0 0 50];
    for k = 1:3
        app.UI.edtTool(k).String = sprintf('%.1f', def(k));
    end
    onApplyTool(app, [], []);
end
