function refreshJobView(app)
% REFRESHJOBVIEW  Ve lai danh sach dong job tu app.S.prog (khong bien dich lai, khong xoa
%   ngu canh / bien P). Dung chung cho refreshJobList va khi doi Teach Pendant.
    n = numel(app.S.prog.lines);
    if n == 0
        items = {'(Job trong - hay them NOP va END)'};
    else
        items = cell(n, 1);
        for k = 1:n
            items{k} = sprintf('%04d  %s', k - 1, app.S.prog.lines{k});
        end
    end
    app.S.cursor = min(max(app.S.cursor, 1), max(n, 1));
    app.UI.lstJob.String = items;
    app.UI.lstJob.Value = app.S.cursor;
    app.UI.lblJobName.String = sprintf('TU %d  JOB: %s', app.S.viewCab, app.S.jobName);
    if app.S.textMode
        app.UI.edtText.String = app.S.jobLines;
    end
end
