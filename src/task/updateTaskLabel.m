function updateTaskLabel(app)
% UPDATETASKLABEL  Dong dang chay cua cac task con (hien canh dong RUN cua job chinh).
    parts = {};
    for i = 1:numel(app.S.tasks)
        t = app.S.tasks{i};
        parts{end+1} = sprintf('SUB%d R%d %s', t.slot, t.robot, t.line); %#ok<AGROW>
    end
    s = strjoin(parts, '  ||  ');
    if strcmp(s, app.S.subLine), return; end
    app.S.subLine = s;
    if isfield(app.UI, 'lblSubLine') && isgraphics(app.UI.lblSubLine)
        setIfChanged(app.UI.lblSubLine, 'String', s);
        setIfChanged(app.UI.lblSubLine, 'Visible', onOff(~isempty(s), 'on', 'off'));
        if isempty(s)
            app.UI.lblExecLine.Position = [0.010 0.140 0.980 0.062];
        else
            app.UI.lblExecLine.Position = [0.010 0.171 0.980 0.031];
        end
    end
end
