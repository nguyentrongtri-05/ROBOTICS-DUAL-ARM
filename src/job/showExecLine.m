function showExecLine(app, pc)
    if pc >= 1 && pc <= numel(app.S.prog.lines)
        app.S.cursor = pc;
        app.UI.lstJob.Value = pc;
        if pc - app.UI.lstJob.ListboxTop > 14 || pc < app.UI.lstJob.ListboxTop
            app.UI.lstJob.ListboxTop = max(1, pc - 4);
        end
        updateCursorMarker(app);
    end
end
