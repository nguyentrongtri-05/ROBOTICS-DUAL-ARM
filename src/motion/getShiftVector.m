function [vec, ok] = getShiftVector(app, u, prog)
    vec = [0; 0; 0];
    ok = false;
    tok = regexp(u, '^SFTON\s+(P\d+)', 'tokens', 'once');
    if isempty(tok), return; end
    if isKey(prog.posP, tok{1})
        vals = prog.posP(tok{1});
    elseif isKey(app.S.posVarsP, tok{1})
        vals = app.S.posVarsP(tok{1});
    else
        return;
    end
    vec = vals(1:3)' / 1000;
    if contains(u, 'UF#(1)')
        vec = app.S.T_world_user1(1:3, 1:3) * vec;
    end
    ok = true;
end
