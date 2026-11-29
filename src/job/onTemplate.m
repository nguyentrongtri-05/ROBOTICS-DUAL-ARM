function onTemplate(app, src, ~)
    items = src.String;
    if src.Value <= 1, return; end
    txt = strtrim(items{src.Value});
    app.UI.edtLine.String = txt;
    src.Value = 1;
    [k, H] = findInstrHelp(txt);
    if k > 0
        showStatus(app, sprintf('[MAU LENH] %s  |  sua tham so roi bam CHEN, bam ? de xem giai thich', H(k).syntax), 'ok');
    end
end
