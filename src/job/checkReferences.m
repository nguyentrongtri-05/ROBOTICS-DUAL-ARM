function e = checkReferences(app, u)
    e = '';
    tokC = regexp(u, '\<(C\d+)\>', 'tokens', 'once');
    if ~isempty(tokC) && ~isKey(app.S.prog.posC, tokC{1})
        e = ['Bien vi tri chua khai bao: ', tokC{1}];
        return;
    end
    if ~isempty(regexp(u, '^(MOVJ|MOVL|MOVC|IMOV|SFTON)\s', 'once'))
        tokP = regexp(u, '\<(P\d+)\>', 'tokens', 'once');
        if ~isempty(tokP) && ~isKey(app.S.posVarsP, tokP{1})
            e = ['Bien vi tri chua khai bao: ', tokP{1}];
            return;
        end
    end
    tokJ = regexp(u, '^JUMP\s+(\*\w+)', 'tokens', 'once');
    if ~isempty(tokJ) && ~isKey(app.S.prog.labels, tokJ{1})
        e = ['Khong tim thay nhan ', tokJ{1}];
        return;
    end
    tokCall = regexp(u, '^(?:CALL|PSTART)\s+JOB:(\w+)', 'tokens', 'once');
    if ~isempty(tokCall) && isempty(loadSubJobLines(app, tokCall{1}))
        e = ['Khong tim thay job con ', tokCall{1}, '.JBI'];
    end
end
