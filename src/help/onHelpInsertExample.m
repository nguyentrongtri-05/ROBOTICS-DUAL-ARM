function onHelpInsertExample(app, ~, ~)
% ONHELPINSERTEXAMPLE  Dua dong vi du cua lenh dang xem vao o soan lenh (tab JOB INFORM).
    T = getHelpTopics();
    t = T(app.UI.lstHelp.Value);
    if isempty(t.example), return; end
    app.UI.edtLine.String = t.example;
    app.UI.tabs.SelectedTab = app.UI.tabJob;
    showStatus(app, ['[HUONG DAN] Da dua vi du vao o soan lenh: ', t.example, '  -> sua tham so roi bam CHEN.'], 'ok');
end
