function [name, val] = selectedVar(app)
    name = '';
    val = [];
    k = app.UI.lstVars.Value;
    if k < 1 || k > numel(app.S.varKeys), return; end
    name = app.S.varKeys{k};
    if name(1) == 'C'
        val = app.S.prog.posC(name);
    else
        val = app.S.prog.posP(name);
    end
end
