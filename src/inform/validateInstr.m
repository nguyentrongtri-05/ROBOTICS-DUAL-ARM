function err = validateInstr(u)
    err = '';
    u = strtrim(upper(u));
    if isempty(u) || startsWith(u, '''') || startsWith(u, '//') || ...
            any(strcmp(u, {'NOP', 'END', 'RET', 'SFTOFF', 'PAUSE'})) || ~isempty(regexp(u, '^\*\w+$', 'once'))
        return;
    end
    tokIf = regexp(u, '^(JUMP|CALL|RET|PAUSE)(.*?)\s+IF\s+(.+)$', 'tokens', 'once');
    if ~isempty(tokIf)
        if ~isValidCondSyntax(tokIf{3})
            err = ['Dieu kien IF sai: ', tokIf{3}, ' - ', condHint()];
            return;
        end
        u = strtrim([tokIf{1}, tokIf{2}]);
        if any(strcmp(u, {'RET', 'PAUSE'})), return; end
    end
    tokW = regexp(u, '^WAIT\s+(.+?)(?:\s+T\s*=\s*[\d\.]+)?$', 'tokens', 'once');
    if ~isempty(tokW)
        if ~isValidCondSyntax(tokW{1})
            err = ['Dieu kien WAIT sai: ', tokW{1}, ' - ', condHint()];
        end
        return;
    end
    pats = {
        '^(SETROBOT|ROBOT)\s+[12]$'
        '^UF#\([01]\)$'
        '^FRAME\s+(USER|WORLD|BASE)'
        '^TIMER\s+T\s*=\s*[\d\.]+$'
        '^DOUT\s+OT#\(([1-9]|10)\)\s+(ON|OFF)$'
        '^PULSE\s+OT#\(([1-9]|10)\)(\s+T\s*=\s*[\d\.]+)?$'
        '^DIN\s+B\d{1,3}\s+IN#\(([1-9]|1[01])\)$'
        '^MSG\s+.+'
        '^JUMP\s+\*\w+$'
        '^CALL\s+JOB:\w+$'
        '^PSTART\s+JOB:\w+\s+SUB[12]$'
        '^PWAIT\s+SUB[12]$'
        '^(SET|ADD|SUB|MUL|DIV)\s+[IBR]\d{1,3}\s+(-?[\d\.]+|[IBR]\d{1,3})$'
        '^(INC|DEC)\s+[IBR]\d{1,3}$'
        '^SFTON\s+P\d+(\s+UF#\(1\))?$'
        '^SETE\s+P\d+\s*\(\s*[1-6]\s*\)\s+(-?[\d\.]+|[IBR]\d{1,3})$'
        '^GETE\s+[IBR]\d{1,3}\s+P\d+\s*\(\s*[1-6]\s*\)$'
        '^(MOVJ\s+EXTA\s*=|EXTA\s*=|ROTATE_A\s*)\s*-?[\d\.]+'
        '^(MOVJ|MOVL|MOVC|IMOV)\s+.+'
    };
    for k = 1:numel(pats)
        if ~isempty(regexp(u, pats{k}, 'once'))
            return;
        end
    end
    err = ['Sai cu phap - ', syntaxHint(u)];
end

function s = condHint()
    s = 'dang dung: IN#(n)=ON|OFF, OT#(n)=ON|OFF hoac I001>=5';
end

function ok = isValidCondSyntax(c)
    c = strtrim(upper(c));
    ok = ~isempty(regexp(c, '^(IN|OT)#\(\d+\)\s*=\s*(ON|OFF)$', 'once')) || ...
         ~isempty(regexp(c, '^[IBR]\d{1,3}\s*(<>|!=|==|<=|>=|=|<|>)\s*(-?[\d\.]+|[IBR]\d{1,3})$', 'once'));
end
