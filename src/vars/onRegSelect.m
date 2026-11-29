function onRegSelect(app, src, ~)
    txt = src.String{src.Value};
    app.UI.edtReg.String = strrep(txt, ' ', '');
end
