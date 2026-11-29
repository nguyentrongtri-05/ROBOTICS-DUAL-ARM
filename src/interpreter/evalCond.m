function [val, valid] = evalCond(app, c)
    val = false;
    valid = true;
    c = strtrim(upper(c));
    tok = regexp(c, '^(IN|OT)#\((\d+)\)\s*=\s*(ON|OFF)$', 'tokens', 'once');
    if ~isempty(tok)
        n = str2double(tok{2});
        if strcmp(tok{1}, 'IN')
            cur = getInput(app, n);
        else
            cur = n >= 1 && n <= 8 && app.S.out(n);
        end
        val = (cur == strcmp(tok{3}, 'ON'));
        return;
    end
    tok = regexp(c, '^([IBR]\d+)\s*(<>|!=|==|<=|>=|=|<|>)\s*(\S+)$', 'tokens', 'once');
    if ~isempty(tok)
        a = getVar(app, tok{1});
        b = getOperand(app, tok{3});
        if isnan(a) || isnan(b)
            valid = false;
            return;
        end
        switch tok{2}
            case {'=', '=='},  val = (a == b);
            case {'<>', '!='}, val = (a ~= b);
            case '<',  val = (a < b);
            case '<=', val = (a <= b);
            case '>',  val = (a > b);
            case '>=', val = (a >= b);
        end
        return;
    end
    valid = false;
end
