function showHelpTopic(app, idx, switchTab)
% SHOWHELPTOPIC  Hien chu de thu idx (getHelpTopics) trong tab HUONG DAN.
    if nargin < 3, switchTab = true; end
    if ~isfield(app.UI, 'lstHelp') || ~isvalid(app.UI.lstHelp), return; end
    T = getHelpTopics();
    idx = min(max(1, idx), numel(T));
    app.UI.lstHelp.Value = idx;
    app.UI.txtHelp.String = T(idx).body;
    if isempty(T(idx).example)
        app.UI.btnHelpExample.Enable = 'off';
        app.UI.btnHelpExample.String = 'CHEN VI DU VAO O SOAN LENH';
    else
        app.UI.btnHelpExample.Enable = 'on';
        app.UI.btnHelpExample.String = ['CHEN VI DU:  ', T(idx).example];
    end
    if switchTab
        app.UI.tabs.SelectedTab = app.UI.tabHelp;
    end
end
